import React from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

export default function Navbar() {
    const { user, logout } = useAuth();
    const navigate = useNavigate();

    const handleLogout = () => { logout(); navigate('/login'); };

    return (
        <nav className="navbar">
            <div className="navbar__brand">
                <div className="navbar__logo">R</div>
                <div>
                    <div className="navbar__title">RAG Assistant</div>
                    <div style={{ color: '#94a3b8', fontSize: '0.85rem' }}>AI knowledge workspace</div>
                </div>
            </div>
            <div className="navbar__links">
                {user ? (
                    <>
                        <Link to="/chat" className="navbar__link">Chat</Link>
                        <Link to="/upload" className="navbar__link">Upload</Link>
                        <Link to="/dashboard" className="navbar__link">Dashboard</Link>
                        <span className="navbar__link">Hi, {user.username}</span>
                        <button onClick={handleLogout} className="navbar__button">Logout</button>
                    </>
                ) : (
                    <>
                        <Link to="/login" className="navbar__link">Login</Link>
                        <Link to="/register" className="navbar__link">Register</Link>
                    </>
                )}
            </div>
        </nav>
    );
}
