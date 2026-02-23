import React, { useState, useEffect } from 'react';
import axios from 'axios';
import './App.css';

function App() {
  const [message, setMessage] = useState('');
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    try {
      const response = await axios.get('/api/test');
      setMessage(response.data.message);
      setUsers(response.data.users || []);
      setLoading(false);
    } catch (error) {
      console.error('Error fetching data:', error);
      setMessage('Error connecting to backend');
      setLoading(false);
    }
  };

  return (
    <div className="App">
      <header className="App-header">
        <h1>React + Laravel Sample Application</h1>
        {loading ? (
          <p>Loading...</p>
        ) : (
          <>
            <p>{message}</p>
            {users.length > 0 && (
              <div className="users-list">
                <h2>Users:</h2>
                <ul>
                  {users.map((user, index) => (
                    <li key={index}>{user.name} - {user.email}</li>
                  ))}
                </ul>
              </div>
            )}
          </>
        )}
      </header>
    </div>
  );
}

export default App;
