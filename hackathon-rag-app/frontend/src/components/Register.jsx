import React, { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { useNavigate, Link } from 'react-router-dom';

export default function Register() {
    const [username, setUsername] = useState('');
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [error, setError] = useState('');
    const { register } = useAuth();
    const navigate = useNavigate();

    const handleSubmit = async (e) => {
        e.preventDefault();
        try {
            await register(username, email, password);
            navigate('/chat');
        } catch (err) {
            const message = err?.response?.data?.detail || err?.response?.data || err?.message || 'Registration failed';
            setError(typeof message === 'string' ? message : JSON.stringify(message));
        }
    };

    return (
        <div style={{ maxWidth: 400, margin: '100px auto', padding: 30, borderRadius: 12, boxShadow: '0 4px 20px rgba(0,0,0,0.1)' }}>
            <h2 style={{ textAlign: 'center', marginBottom: 20 }}>Register</h2>
            {error && <p style={{ color: 'red', textAlign: 'center' }}>{error}</p>}
            <form onSubmit={handleSubmit}>
                <input type="text" placeholder="Username" value={username}
                    onChange={e => setUsername(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <input type="email" placeholder="Email" value={email}
                    onChange={e => setEmail(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <input type="password" placeholder="Password" value={password}
                    onChange={e => setPassword(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <button type="submit" style={{ width: '100%', padding: 12, background: '#2196F3', color: 'white', border: 'none', borderRadius: 6, fontSize: 16, cursor: 'pointer' }}>
                    Register
                </button>
            </form>
            <p style={{ textAlign: 'center', marginTop: 15 }}>Have an account? <Link to="/login">Login</Link></p>
        </div>
    );
}
