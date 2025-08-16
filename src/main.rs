use clap::{Parser, Subcommand};
use sc_cli::{ChainSpec, RuntimeVersion, SubstrateCli};
use sc_service::config::PrometheusConfig;
use sp_core::crypto::Ss58Codec;
use std::path::PathBuf;

use titan_node::{node::*, runtime::*};

#[derive(Parser)]
#[command(author, version, about, long_about = None)]
struct Cli {
    #[command(subcommand)]
    command: Option<Commands>,

    #[arg(long, value_name = "PATH")]
    base_path: Option<PathBuf>,

    #[arg(long, value_name = "HOSTNAME")]
    listen_addr: Option<String>,

    #[arg(long, value_name = "PORT")]
    port: Option<u16>,

    #[arg(long, value_name = "URI")]
    ws_external: Option<String>,

    #[arg(long, value_name = "URI")]
    rpc_external: Option<String>,

    #[arg(long, value_name = "PATH")]
    keystore_path: Option<PathBuf>,

    #[arg(long)]
    validator: bool,

    #[arg(long, value_name = "NAME")]
    name: Option<String>,

    #[arg(long)]
    dev: bool,
}

#[derive(Subcommand)]
enum Commands {
    /// Build a chain specification.
    BuildSpec {
        #[arg(long)]
        raw: bool,
        #[arg(long)]
        chain: Option<String>,
    },
    /// Export the genesis state of the parachain.
    ExportGenesisState {
        #[arg(long)]
        chain: Option<String>,
        #[arg(long)]
        output: Option<PathBuf>,
    },
    /// Export the genesis wasm of the parachain.
    ExportGenesisWasm {
        #[arg(long)]
        chain: Option<String>,
        #[arg(long)]
        output: Option<PathBuf>,
    },
    /// Key management cli utilities
    #[command(subcommand)]
    Key(KeySubcommand),
    /// Run a node
    Run,
}

#[derive(Subcommand)]
enum KeySubcommand {
    /// Generate a random node libp2p identity key, save it to file and print its peer ID
    GenerateNodeKey {
        #[arg(long)]
        file: PathBuf,
    },
    /// Generate a random account key, save it to file and print its public URI
    Generate {
        #[arg(long)]
        password: Option<String>,
        #[arg(long)]
        file: Option<PathBuf>,
        #[arg(long)]
        scheme: Option<String>,
    },
    /// Insert a key to the keystore.
    Insert {
        #[arg(long)]
        scheme: String,
        #[arg(long)]
        suri: String,
        #[arg(long)]
        password: Option<String>,
    },
    /// Inspect a key. (Display public details and optionally the full public key)
    Inspect {
        #[arg(long)]
        password: Option<String>,
        #[arg(long)]
        public: bool,
        #[arg(long)]
        suri: String,
        #[arg(long)]
        scheme: Option<String>,
    },
}

impl SubstrateCli for Cli {
    fn impl_name() -> String {
        "TiTan Node".into()
    }

    fn impl_version() -> String {
        env!("CARGO_PKG_VERSION").into()
    }

    fn description() -> String {
        "TiTan Private Blockchain Node".into()
    }

    fn author() -> String {
        env!("CARGO_PKG_AUTHORS").into()
    }

    fn support_url() -> String {
        "https://github.com/titan-blockchain".into()
    }

    fn copyright_start_year() -> i32 {
        2024
    }

    fn load_spec(&self, id: &str) -> std::result::Result<Box<dyn sc_service::ChainSpec>, String> {
        Ok(match id {
            "dev" => Box::new(chain_spec::development_config()),
            "local" => Box::new(chain_spec::local_testnet_config()),
            "" | "titan" => Box::new(chain_spec::titan_config()),
            path => {
                let path = std::path::Path::new(path);
                if path.exists() {
                    Box::new(chain_spec::ChainSpec::from_json_file(path.clone())?)
                } else {
                    return Err(format!("Chain spec not found: {}", id));
                }
            }
        })
    }

    fn native_runtime_version(_: &Box<dyn ChainSpec>) -> &'static RuntimeVersion {
        &runtime::VERSION
    }
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let cli = Cli::parse();

    match &cli.command {
        Some(Commands::BuildSpec { raw, chain }) => {
            let runner = cli.create_runner(&chain.as_deref().unwrap_or("titan"))?;
            runner.sync_run(|config| {
                let spec = config.chain_spec.expect("Chain spec must be provided");
                let json = sc_service::chain_ops::build_spec(&*spec, *raw)?;
                println!("{}", json);
                Ok(())
            })?;
        }
        Some(Commands::ExportGenesisState { chain, output }) => {
            let runner = cli.create_runner(&chain.as_deref().unwrap_or("titan"))?;
            runner.sync_run(|config| {
                let spec = config.chain_spec.expect("Chain spec must be provided");
                let genesis_state = spec.build_storage()?;
                let genesis_state = sc_service::chain_ops::export_genesis_state(&genesis_state)?;
                if let Some(output) = output {
                    std::fs::write(output, genesis_state)?;
                } else {
                    println!("{}", hex::encode(genesis_state));
                }
                Ok(())
            })?;
        }
        Some(Commands::ExportGenesisWasm { chain, output }) => {
            let runner = cli.create_runner(&chain.as_deref().unwrap_or("titan"))?;
            runner.sync_run(|config| {
                let spec = config.chain_spec.expect("Chain spec must be provided");
                let wasm = spec.build_storage()?;
                let wasm = sc_service::chain_ops::export_genesis_wasm(&wasm)?;
                if let Some(output) = output {
                    std::fs::write(output, wasm)?;
                } else {
                    println!("{}", hex::encode(wasm));
                }
                Ok(())
            })?;
        }
        Some(Commands::Key(cmd)) => {
            let runner = cli.create_runner(&"titan")?;
            runner.sync_run(|config| {
                match cmd {
                    KeySubcommand::GenerateNodeKey { file } => {
                        let path = file.as_path();
                        if path.exists() {
                            std::fs::remove_file(path)?;
                        }
                        let node_key = sc_network::config::build_multiaddr_with_node_id_public(
                            &sc_network::config::MultiaddrWithPeerId::empty(),
                            &sc_network::config::identity::ed25519::Keypair::generate(),
                        );
                        let peer_id = node_key.peer_id;
                        std::fs::write(path, peer_id.to_base58())?;
                        println!("Node key saved to file");
                        println!("Peer ID: {}", peer_id);
                    }
                    KeySubcommand::Generate { password, file, scheme } => {
                        let scheme = scheme.as_deref().unwrap_or("sr25519");
                        let suri = sc_cli::utils::generate_crypto_account(scheme, password.as_deref())?;
                        if let Some(file) = file {
                            std::fs::write(file, suri)?;
                        } else {
                            println!("{}", suri);
                        }
                    }
                    KeySubcommand::Insert { scheme, suri, password } => {
                        let chain_spec = config.chain_spec.expect("Chain spec must be provided");
                        let keystore = config.keystore_container.sync_keystore();
                        let public = sc_cli::utils::insert_into_keystore(
                            &keystore,
                            scheme,
                            suri,
                            password.as_deref(),
                        )?;
                        println!("Public key (hex): {}", hex::encode(public));
                    }
                    KeySubcommand::Inspect { password, public, suri, scheme } => {
                        let chain_spec = config.chain_spec.expect("Chain spec must be provided");
                        let keystore = config.keystore_container.sync_keystore();
                        let public = sc_cli::utils::inspect_keystore(
                            &keystore,
                            scheme.as_deref(),
                            suri,
                            password.as_deref(),
                            *public,
                        )?;
                        println!("Public key (hex): {}", hex::encode(public));
                    }
                }
                Ok(())
            })?;
        }
        Some(Commands::Run) | None => {
            let runner = cli.create_runner(&"titan")?;
            runner.run_node_until_exit(|config| async move {
                let mut config = config;
                
                // Override config with CLI arguments
                if let Some(base_path) = cli.base_path {
                    config.base_path = base_path;
                }
                if let Some(listen_addr) = cli.listen_addr {
                    config.network.listen_addr = listen_addr.parse().unwrap();
                }
                if let Some(port) = cli.port {
                    config.network.port = port;
                }
                if let Some(ws_external) = cli.ws_external {
                    config.network.ws_external = Some(ws_external.parse().unwrap());
                }
                if let Some(rpc_external) = cli.rpc_external {
                    config.network.rpc_external = Some(rpc_external.parse().unwrap());
                }
                if let Some(keystore_path) = cli.keystore_path {
                    config.keystore_path = keystore_path;
                }
                if cli.validator {
                    config.role = sc_service::Role::Authority;
                }
                if let Some(name) = cli.name {
                    config.network.node_name = name;
                }

                if cli.dev {
                    new_node_dev(config).await
                } else {
                    new_node(config).await
                }
            })?;
        }
    }

    Ok(())
}

mod chain_spec {
    use sc_service::ChainSpec;
    use sp_core::{crypto::UncheckedInto, sr25519, Pair};
    use sp_runtime::traits::{IdentifyAccount, Verify};

    use crate::runtime::{AccountId, Signature};

    /// The default XCM version to set in genesis config.
    const SAFE_XCM_VERSION: u32 = xcm::prelude::XCM_VERSION;

    type AccountPublic = <Signature as Verify>::Signer;

    /// Generate an account ID from seed.
    fn get_account_id_from_seed<TPublic: Public>(seed: &str) -> AccountId
    where
        AccountPublic: From<<TPublic::Pair as Pair>::Public>,
    {
        AccountPublic::from(get_from_seed::<TPublic>(seed)).into_account()
    }

    /// Generate a crypto pair from seed.
    fn get_from_seed<TPublic: Public>(seed: &str) -> <TPublic::Pair as Pair>::Public {
        TPublic::Pair::from_string(&format!("//{}", seed), None)
            .expect("static values are valid; qed")
            .public()
    }

    /// Generate an Aura authority key.
    fn get_aura_authority_from_seed(seed: &str) -> AuraId {
        get_from_seed::<AuraId>(seed)
    }

    /// Generate a Grandpa authority key.
    fn get_grandpa_authority_from_seed(seed: &str) -> GrandpaId {
        get_from_seed::<GrandpaId>(seed)
    }

    fn titan_testnet_genesis(
        wasm_binary: &[u8],
        initial_authorities: Vec<(AuraId, GrandpaId)>,
        root_key: AccountId,
        endowed_accounts: Vec<AccountId>,
        enable_println: bool,
    ) -> titan_runtime::GenesisConfig {
        titan_runtime::GenesisConfig {
            system: titan_runtime::SystemConfig {
                // Add Wasm runtime to storage.
                code: wasm_binary.to_vec(),
                ..Default::default()
            },
            balances: titan_runtime::BalancesConfig {
                // Configure endowed accounts with initial balance of 1 << 60.
                balances: endowed_accounts.iter().cloned().map(|k| (k, 1 << 60)).collect(),
            },
            aura: titan_runtime::AuraConfig {
                authorities: initial_authorities.iter().map(|x| (x.0.clone())).collect(),
            },
            grandpa: titan_runtime::GrandpaConfig {
                authorities: initial_authorities.iter().map(|x| (x.1.clone(), 1)).collect(),
            },
            sudo: titan_runtime::SudoConfig {
                // Assign network admin rights.
                key: Some(root_key),
            },
            // Enable the block production, staking, and session pallets.
            session: titan_runtime::SessionConfig {
                keys: initial_authorities
                    .iter()
                    .map(|x| {
                        (
                            x.0.clone(),
                            x.0.clone(),
                            titan_runtime::SessionKeys {
                                aura: x.0.clone(),
                                grandpa: x.1.clone(),
                            },
                        )
                    })
                    .collect(),
            },
            staking: titan_runtime::StakingConfig {
                minimum_validator_count: 1,
                validator_count: initial_authorities.len() as u32,
                stakers: initial_authorities
                    .iter()
                    .map(|x| {
                        (
                            x.0.clone(),
                            x.0.clone(),
                            1_000_000_000_000_000,
                            titan_runtime::StakerStatus::Validator,
                        )
                    })
                    .collect(),
                ..Default::default()
            },
            transaction_payment: titan_runtime::TransactionPaymentConfig {},
        }
    }

    /// Development config (single validator Alice)
    pub fn development_config() -> ChainSpec {
        // Give your base currency a unit name and decimal places
        let mut properties = sc_chain_spec::Properties::new();
        properties.insert("tokenSymbol".into(), "TITAN".into());
        properties.insert("tokenDecimals".into(), 12.into());
        properties.insert("ss58Format".into(), 42.into());

        ChainSpec::from_genesis(
            // Name
            "Development",
            // ID
            "dev",
            ChainType::Development,
            move || {
                titan_testnet_genesis(
                    WASM_BINARY,
                    // Initial PoA authorities
                    vec![(
                        get_aura_authority_from_seed("Alice"),
                        get_grandpa_authority_from_seed("Alice"),
                    )],
                    // Sudo account
                    get_account_id_from_seed::<sr25519::Public>("Alice"),
                    // Pre-funded accounts
                    vec![
                        get_account_id_from_seed::<sr25519::Public>("Alice"),
                        get_account_id_from_seed::<sr25519::Public>("Bob"),
                        get_account_id_from_seed::<sr25519::Public>("Alice//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Bob//stash"),
                    ],
                    true,
                )
            },
            // Bootnodes
            vec![],
            // Telemetry
            None,
            // Protocol ID
            Some("titan-dev"),
            // Fork ID
            None,
            // Properties
            Some(properties),
            // Extensions
            None,
        )
    }

    /// Local testnet config (multivalidator Alice + Bob)
    pub fn local_testnet_config() -> ChainSpec {
        // Give your base currency a unit name and decimal places
        let mut properties = sc_chain_spec::Properties::new();
        properties.insert("tokenSymbol".into(), "TITAN".into());
        properties.insert("tokenDecimals".into(), 12.into());
        properties.insert("ss58Format".into(), 42.into());

        ChainSpec::from_genesis(
            // Name
            "Local Testnet",
            // ID
            "local_testnet",
            ChainType::Local,
            move || {
                titan_testnet_genesis(
                    WASM_BINARY,
                    // Initial PoA authorities
                    vec![
                        (
                            get_aura_authority_from_seed("Alice"),
                            get_grandpa_authority_from_seed("Alice"),
                        ),
                        (
                            get_aura_authority_from_seed("Bob"),
                            get_grandpa_authority_from_seed("Bob"),
                        ),
                    ],
                    // Sudo account
                    get_account_id_from_seed::<sr25519::Public>("Alice"),
                    // Pre-funded accounts
                    vec![
                        get_account_id_from_seed::<sr25519::Public>("Alice"),
                        get_account_id_from_seed::<sr25519::Public>("Bob"),
                        get_account_id_from_seed::<sr25519::Public>("Charlie"),
                        get_account_id_from_seed::<sr25519::Public>("Dave"),
                        get_account_id_from_seed::<sr25519::Public>("Eve"),
                        get_account_id_from_seed::<sr25519::Public>("Ferdie"),
                        get_account_id_from_seed::<sr25519::Public>("Alice//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Bob//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Charlie//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Dave//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Eve//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Ferdie//stash"),
                    ],
                    true,
                )
            },
            // Bootnodes
            vec![],
            // Telemetry
            None,
            // Protocol ID
            Some("titan-local"),
            // Fork ID
            None,
            // Properties
            Some(properties),
            // Extensions
            None,
        )
    }

    /// TiTan mainnet config
    pub fn titan_config() -> ChainSpec {
        // Give your base currency a unit name and decimal places
        let mut properties = sc_chain_spec::Properties::new();
        properties.insert("tokenSymbol".into(), "TITAN".into());
        properties.insert("tokenDecimals".into(), 12.into());
        properties.insert("ss58Format".into(), 42.into());

        ChainSpec::from_genesis(
            // Name
            "TiTan",
            // ID
            "titan",
            ChainType::Live,
            move || {
                titan_testnet_genesis(
                    WASM_BINARY,
                    // Initial PoA authorities
                    vec![
                        (
                            get_aura_authority_from_seed("Alice"),
                            get_grandpa_authority_from_seed("Alice"),
                        ),
                        (
                            get_aura_authority_from_seed("Bob"),
                            get_grandpa_authority_from_seed("Bob"),
                        ),
                        (
                            get_aura_authority_from_seed("Charlie"),
                            get_grandpa_authority_from_seed("Charlie"),
                        ),
                        (
                            get_aura_authority_from_seed("Dave"),
                            get_grandpa_authority_from_seed("Dave"),
                        ),
                    ],
                    // Sudo account
                    get_account_id_from_seed::<sr25519::Public>("Alice"),
                    // Pre-funded accounts
                    vec![
                        get_account_id_from_seed::<sr25519::Public>("Alice"),
                        get_account_id_from_seed::<sr25519::Public>("Bob"),
                        get_account_id_from_seed::<sr25519::Public>("Charlie"),
                        get_account_id_from_seed::<sr25519::Public>("Dave"),
                        get_account_id_from_seed::<sr25519::Public>("Alice//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Bob//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Charlie//stash"),
                        get_account_id_from_seed::<sr25519::Public>("Dave//stash"),
                    ],
                    false,
                )
            },
            // Bootnodes
            vec![],
            // Telemetry
            None,
            // Protocol ID
            Some("titan"),
            // Fork ID
            None,
            // Properties
            Some(properties),
            // Extensions
            None,
        )
    }
}
