// Configuration - Change this based on your Docker setup
const API_BASE_URL = 'http://localhost:5000/api';

// Update API URL display
document.getElementById('apiUrl').textContent = API_BASE_URL;

// Check backend status on load
async function checkBackendStatus() {
    const statusDiv = document.getElementById('status');
    try {
        const response = await fetch(`${API_BASE_URL}/health`);
        const data = await response.json();
        
        statusDiv.innerHTML = `
            <h3 style="color: #28a745; margin-bottom: 10px;">✅ Backend Connected!</h3>
            <p><strong>Status:</strong> ${data.status}</p>
            <p><strong>Database:</strong> ${data.database}</p>
            <p><strong>Message:</strong> ${data.message}</p>
        `;
        statusDiv.className = 'status-box success';
    } catch (error) {
        statusDiv.innerHTML = `
            <h3 style="color: #dc3545; margin-bottom: 10px;">❌ Backend Disconnected</h3>
            <p><strong>Error:</strong> ${error.message}</p>
            <p>Make sure the backend container is running on port 5000</p>
        `;
        statusDiv.className = 'status-box error';
    }
}

// Load users from database
async function loadUsers() {
    const usersDiv = document.getElementById('users');
    usersDiv.innerHTML = '<p>Loading users...</p>';
    
    try {
        const response = await fetch(`${API_BASE_URL}/users`);
        const data = await response.json();
        
        if (data.users.length === 0) {
            usersDiv.innerHTML = '<p style="color: #666;">No users found. Add some users!</p>';
            return;
        }
        
        usersDiv.innerHTML = data.users.map(user => `
            <div class="user-card">
                <h3>${user.name}</h3>
                <p>📧 ${user.email}</p>
                <p style="font-size: 0.9em; color: #999;">ID: ${user.id} | Created: ${new Date(user.created_at).toLocaleString()}</p>
            </div>
        `).join('');
    } catch (error) {
        usersDiv.innerHTML = `<p style="color: #dc3545;">Error loading users: ${error.message}</p>`;
    }
}

// Add new user
async function addUser(event) {
    event.preventDefault();
    
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;
    const messageDiv = document.getElementById('message');
    
    try {
        const response = await fetch(`${API_BASE_URL}/users`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ name, email })
        });
        
        const data = await response.json();
        
        if (response.ok) {
            messageDiv.textContent = `✅ User "${data.user.name}" added successfully!`;
            messageDiv.className = 'message success';
            
            // Clear form
            document.getElementById('userForm').reset();
            
            // Reload users
            loadUsers();
            
            // Hide message after 3 seconds
            setTimeout(() => {
                messageDiv.style.display = 'none';
            }, 3000);
        } else {
            throw new Error(data.error || 'Failed to add user');
        }
    } catch (error) {
        messageDiv.textContent = `❌ Error: ${error.message}`;
        messageDiv.className = 'message error';
    }
}

// Event listeners
document.getElementById('loadUsers').addEventListener('click', loadUsers);
document.getElementById('userForm').addEventListener('submit', addUser);

// Check status on page load
checkBackendStatus();

