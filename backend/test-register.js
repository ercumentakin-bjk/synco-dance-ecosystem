const http = require('http');

const data = JSON.stringify({
    email: 'admin@synco.com',
    password: 'dance123',
    fullName: 'Synco Admin',
    role: 'DANCER',
});

const options = {
    hostname: '192.168.1.37',
    port: 3000,
    path: '/auth/register',
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'Content-Length': data.length,
    },
};

const req = http.request(options, (res) => {
    console.log(`STATUS: ${res.statusCode}`);
    res.setEncoding('utf8');
    res.on('data', (chunk) => {
        console.log(`BODY: ${chunk}`);
    });
});

req.on('error', (e) => {
    console.error(`problem with request: ${e.message}`);
});

req.write(data);
req.end();
