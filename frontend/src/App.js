import React, { useState, useEffect } from 'react';
import { ApiPromise, WsProvider } from '@polkadot/api';
import { Keyring } from '@polkadot/keyring';
import { mnemonicGenerate } from '@polkadot/util-crypto';
import Identicon from '@polkadot/react-identicon';
import './App.css';

function App() {
  const [api, setApi] = useState(null);
  const [isConnected, setIsConnected] = useState(false);
  const [account, setAccount] = useState(null);
  const [balance, setBalance] = useState(null);
  const [accounts, setAccounts] = useState([]);
  const [selectedAccount, setSelectedAccount] = useState(null);
  const [recipient, setRecipient] = useState('');
  const [amount, setAmount] = useState('');
  const [loading, setLoading] = useState(false);

  // Connect to TiTan blockchain
  useEffect(() => {
    const connectToChain = async () => {
      try {
        const wsProvider = new WsProvider('ws://127.0.0.1:9944');
        const apiInstance = await ApiPromise.create({ provider: wsProvider });
        setApi(apiInstance);
        setIsConnected(true);
        console.log('Connected to TiTan blockchain');
      } catch (error) {
        console.error('Failed to connect to TiTan blockchain:', error);
      }
    };

    connectToChain();
  }, []);

  // Generate new account
  const generateAccount = () => {
    const mnemonic = mnemonicGenerate();
    const keyring = new Keyring({ type: 'sr25519' });
    const newAccount = keyring.addFromMnemonic(mnemonic);
    
    setAccounts(prev => [...prev, {
      address: newAccount.address,
      mnemonic: mnemonic,
      name: `Account ${prev.length + 1}`
    }]);
    
    console.log('New account generated:', {
      address: newAccount.address,
      mnemonic: mnemonic
    });
  };

  // Select account
  const selectAccount = (account) => {
    setSelectedAccount(account);
    if (api && account) {
      fetchBalance(account.address);
    }
  };

  // Fetch balance
  const fetchBalance = async (address) => {
    if (!api) return;
    
    try {
      const { data: { free } } = await api.query.system.account(address);
      setBalance(free.toString());
    } catch (error) {
      console.error('Failed to fetch balance:', error);
    }
  };

  // Transfer tokens
  const transferTokens = async () => {
    if (!api || !selectedAccount || !recipient || !amount) {
      alert('Please fill in all fields');
      return;
    }

    setLoading(true);
    try {
      const keyring = new Keyring({ type: 'sr25519' });
      const sender = keyring.addFromMnemonic(selectedAccount.mnemonic);
      
      const transfer = api.tx.balances.transfer(recipient, amount);
      const hash = await transfer.signAndSend(sender);
      
      console.log('Transfer successful:', hash.toHex());
      alert('Transfer successful!');
      
      // Refresh balance
      fetchBalance(selectedAccount.address);
      
      // Clear form
      setRecipient('');
      setAmount('');
    } catch (error) {
      console.error('Transfer failed:', error);
      alert('Transfer failed: ' + error.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="App">
      <header className="App-header">
        <h1>🚀 TiTan Private Chain</h1>
        <div className="connection-status">
          Status: {isConnected ? '🟢 Connected' : '🔴 Disconnected'}
        </div>
      </header>

      <main className="App-main">
        <div className="container">
          {/* Account Management */}
          <section className="section">
            <h2>👤 Account Management</h2>
            <button onClick={generateAccount} className="btn btn-primary">
              Generate New Account
            </button>
            
            {accounts.length > 0 && (
              <div className="accounts-list">
                <h3>Your Accounts:</h3>
                {accounts.map((acc, index) => (
                  <div 
                    key={index} 
                    className={`account-item ${selectedAccount?.address === acc.address ? 'selected' : ''}`}
                    onClick={() => selectAccount(acc)}
                  >
                    <Identicon value={acc.address} size={32} />
                    <div className="account-info">
                      <div className="account-name">{acc.name}</div>
                      <div className="account-address">{acc.address}</div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </section>

          {/* Account Details */}
          {selectedAccount && (
            <section className="section">
              <h2>💰 Account Details</h2>
              <div className="account-details">
                <Identicon value={selectedAccount.address} size={64} />
                <div className="account-info">
                  <h3>{selectedAccount.name}</h3>
                  <p><strong>Address:</strong> {selectedAccount.address}</p>
                  <p><strong>Balance:</strong> {balance ? `${balance} TITAN` : 'Loading...'}</p>
                </div>
              </div>
            </section>
          )}

          {/* Transfer */}
          {selectedAccount && (
            <section className="section">
              <h2>💸 Transfer Tokens</h2>
              <div className="transfer-form">
                <div className="form-group">
                  <label>Recipient Address:</label>
                  <input
                    type="text"
                    value={recipient}
                    onChange={(e) => setRecipient(e.target.value)}
                    placeholder="Enter recipient address"
                    className="form-input"
                  />
                </div>
                <div className="form-group">
                  <label>Amount (TITAN):</label>
                  <input
                    type="number"
                    value={amount}
                    onChange={(e) => setAmount(e.target.value)}
                    placeholder="Enter amount"
                    className="form-input"
                  />
                </div>
                <button 
                  onClick={transferTokens} 
                  disabled={loading}
                  className="btn btn-success"
                >
                  {loading ? 'Processing...' : 'Send Transfer'}
                </button>
              </div>
            </section>
          )}

          {/* Blockchain Info */}
          <section className="section">
            <h2>📊 Blockchain Information</h2>
            <div className="blockchain-info">
              <p><strong>Network:</strong> TiTan Private Chain</p>
              <p><strong>Consensus:</strong> Proof of Stake (Aura + Grandpa)</p>
              <p><strong>Token:</strong> TITAN</p>
              <p><strong>Block Time:</strong> ~6 seconds</p>
            </div>
          </section>
        </div>
      </main>

      <footer className="App-footer">
        <p>TiTan Private Chain - Built with Substrate Framework</p>
      </footer>
    </div>
  );
}

export default App;
