import React, { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { useNavigate, Link } from 'react-router-dom';

export default function Login() {
    const [username, setUsername] = useState('');
    const [password, setPassword] = useState('');
    const [error, setError] = useState('');
    const { login } = useAuth();
    const navigate = useNavigate();

    const handleSubmit = async (e) => {
        e.preventDefault();
        try {
            await login(username, password);
            navigate('/chat');
        } catch (err) {
            const message = err?.response?.data?.detail || err?.response?.data || err?.message || 'Login failed';
            setError(typeof message === 'string' ? message : JSON.stringify(message));
        }
    };

    return (
        <div style={{ maxWidth: 400, margin: '100px auto', padding: 30, borderRadius: 12, boxShadow: '0 4px 20px rgba(0,0,0,0.1)' }}>
            <h2 style={{ textAlign: 'center', marginBottom: 20 }}>Login</h2>
            {error && <p style={{ color: 'red', textAlign: 'center' }}>{error}</p>}
            <form onSubmit={handleSubmit}>
                <input type="text" placeholder="Username" value={username}
                    onChange={e => setUsername(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <input type="password" placeholder="Password" value={password}
                    onChange={e => setPassword(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <button type="submit" style={{ width: '100%', padding: 12, background: '#4CAF50', color: 'white', border: 'none', borderRadius: 6, fontSize: 16, cursor: 'pointer' }}>
                    Login
                </button>
            </form>
            <p style={{ textAlign: 'center', marginTop: 15 }}>No account? <Link to="/register">Register</Link></p>
        </div>
    );
}
