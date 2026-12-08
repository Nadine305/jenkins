
const express = require('express');

const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', (req, res) => {
    res.send(`
        <h1>Hello from Node.js!</h1>
        <h2>Multi-stage Docker Build</h2>
        <p>Successfully deployed using Jenkins CI/CD.</p>
    `);
});

app.get('/health', (req, res) => {
    res.status(200).json({
        status: 'healthy'
    });
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server running on port ${PORT}`);
});
 
