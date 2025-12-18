// server.js
import express from 'express';
import sqlite3 from 'sqlite3';
import bodyParser from 'body-parser';
import cors from 'cors';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const app = express();
const PORT = process.env.PORT || 89;  // Changed from 3000 to 80

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(express.static(join(__dirname, 'public')));

// Initialize SQLite database
const db = new sqlite3.Database('./family_members.db', (err) => {
    if (err) {
        console.error('Error opening database', err.message);
    } else {
        console.log('Connected to SQLite database.');
    }
});

// Create tables if they don't exist
db.serialize(() => {
    // Families table
    db.run(`CREATE TABLE IF NOT EXISTS families (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        family_name TEXT NOT NULL,
        sector TEXT NOT NULL DEFAULT 'Kibungo',
        cell TEXT,
        village TEXT,
        head_of_family TEXT NOT NULL,
        contact_phone TEXT,
        email TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )`);

    // Members table
    db.run(`CREATE TABLE IF NOT EXISTS members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        family_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT,
        relationship TEXT NOT NULL,
        age INTEGER,
        occupation TEXT,
        education_level TEXT,
        role_in_family TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(family_id) REFERENCES families(id) ON DELETE CASCADE
    )`);

    // Performance duties table
    db.run(`CREATE TABLE IF NOT EXISTS performance_duties (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER,
        family_id INTEGER NOT NULL,
        duty TEXT NOT NULL,
        category TEXT DEFAULT 'General',
        status TEXT DEFAULT 'Pending',
        due_date DATE,
        completed_date DATE,
        progress INTEGER DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(member_id) REFERENCES members(id) ON DELETE SET NULL,
        FOREIGN KEY(family_id) REFERENCES families(id) ON DELETE CASCADE
    )`);

    console.log('Database tables created/verified');
});

// Routes
app.get('/', (req, res) => {
    res.sendFile(join(__dirname, 'public', 'index.html'));
});

app.get('/dashboard', (req, res) => {
    res.sendFile(join(__dirname, 'public', 'dashboard.html'));
});

app.get('/system', (req, res) => {
    res.sendFile(join(__dirname, 'public', 'system.html'));
});

// API Routes
app.get('/api', (req, res) => {
    res.json({ 
        message: 'DUHIGURE MU MIRYANGO API is running',
        version: '1.0.0',
        endpoints: [
            '/api/families',
            '/api/members',
            '/api/duties',
            '/api/stats'
        ]
    });
});

// ========== FAMILY ROUTES ==========

// Get all families
app.get('/api/families', (req, res) => {
    const query = `
        SELECT f.*, 
               COUNT(m.id) as member_count,
               COALESCE(AVG(pd.progress), 0) as avg_progress
        FROM families f
        LEFT JOIN members m ON f.id = m.family_id
        LEFT JOIN performance_duties pd ON f.id = pd.family_id
        GROUP BY f.id
        ORDER BY f.family_name
    `;
    
    db.all(query, [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

// Create a new family
app.post('/api/families', (req, res) => {
    const { 
        family_name, 
        sector, 
        cell, 
        village, 
        head_of_family, 
        contact_phone, 
        email 
    } = req.body;

    if (!family_name || !head_of_family) {
        return res.status(400).json({ error: 'Family name and head of family are required' });
    }

    const insertFamily = `
        INSERT INTO families 
        (family_name, sector, cell, village, head_of_family, contact_phone, email) 
        VALUES (?, ?, ?, ?, ?, ?, ?)
    `;
    
    db.run(insertFamily, [
        family_name, 
        sector || 'Kibungo', 
        cell || '', 
        village || '', 
        head_of_family, 
        contact_phone || '', 
        email || ''
    ], function(err) {
        if (err) return res.status(500).json({ error: err.message });
        res.status(201).json({ 
            message: 'Family created successfully', 
            family_id: this.lastID
        });
    });
});

// ========== STATISTICS ROUTES ==========

// Get dashboard statistics
app.get('/api/stats', (req, res) => {
    const stats = {};

    db.get(`SELECT COUNT(*) as count FROM families`, [], (err, row) => {
        if (err) return res.status(500).json({ error: err.message });
        stats.totalFamilies = row.count;

        db.get(`SELECT COUNT(*) as count FROM members`, [], (err, row) => {
            if (err) return res.status(500).json({ error: err.message });
            stats.totalMembers = row.count;

            db.get(`SELECT COUNT(*) as count FROM performance_duties`, [], (err, row) => {
                if (err) return res.status(500).json({ error: err.message });
                stats.totalDuties = row.count;

                res.json(stats);
            });
        });
    });
});

// Add sample data
app.post('/api/sample-data', (req, res) => {
    const sampleFamilies = [
        ['Mukunzi Family', 'Kibungo', 'Cell 1', 'Village A', 'John Mukunzi', '0788123456', 'mukunzi@example.com'],
        ['Test Family 1', 'Kibungo', 'Cell 2', 'Village B', 'Test Head 1', '0788000001', 'test1@example.com'],
        ['Samuel Family', 'Kibungo', 'Cell 4', 'Village D', 'Samuel Izabayo', '0978666665', 'samuel@example.com']
    ];

    let completed = 0;
    const errors = [];

    sampleFamilies.forEach((family, index) => {
        db.run(`INSERT INTO families (family_name, sector, cell, village, head_of_family, contact_phone, email) 
                VALUES (?, ?, ?, ?, ?, ?, ?)`, family, function(err) {
            if (err) {
                errors.push({ family: family[0], error: err.message });
            }
            
            completed++;
            
            if (completed === sampleFamilies.length) {
                if (errors.length > 0) {
                    res.status(500).json({ 
                        message: 'Some sample data failed to insert',
                        errors 
                    });
                } else {
                    res.json({ 
                        message: 'Sample data inserted successfully',
                        families_created: sampleFamilies.length
                    });
                }
            }
        });
    });
});

// Start server
app.listen(PORT, () => {
    console.log(`🚀 DUHIGURE MU MIRYANGO Server running on port ${PORT}`);
    console.log(`📊 API endpoints available at /api`);
    console.log(`🏠 Frontend available at /`);
    console.log(`📋 Dashboard at /dashboard`);
    console.log(`🔧 System page at /system`);
});