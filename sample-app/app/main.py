from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.responses import RedirectResponse, HTMLResponse
from fastapi.security import OAuth2AuthorizationCodeBearer
from authlib.integrations.starlette_client import OAuth
from starlette.middleware.sessions import SessionMiddleware
from starlette.requests import Request
import os
import httpx

app = FastAPI(title="Sample DevOps App")

# Session middleware for OAuth flow
app.add_middleware(SessionMiddleware, secret_key=os.getenv("SESSION_SECRET", "your-secret-key-change-in-production"))

# OAuth configuration
oauth = OAuth()
oauth.register(
    name='keycloak',
    client_id=os.getenv('OIDC_CLIENT_ID', 'sample-app'),
    client_secret=os.getenv('OIDC_CLIENT_SECRET', 'sample-app-client-secret'),
    server_metadata_url=os.getenv('OIDC_DISCOVERY_URL', 'http://keycloak:80/realms/master/.well-known/openid-configuration'),
    client_kwargs={
        'scope': 'openid profile email'
    }
)

# OAuth2 scheme for documentation
oauth2_scheme = OAuth2AuthorizationCodeBearer(
    authorizationUrl=os.getenv('OIDC_AUTH_URL', 'http://keycloak/realms/master/protocol/openid-connect/auth'),
    tokenUrl=os.getenv('OIDC_TOKEN_URL', 'http://keycloak/realms/master/protocol/openid-connect/token'),
)


async def get_current_user(request: Request):
    """Dependency to get current authenticated user"""
    user = request.session.get('user')
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Not authenticated",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user


@app.get("/")
async def root():
    """Public homepage"""
    return HTMLResponse(content="""
    <html>
        <head>
            <title>DevOps Sample App</title>
            <style>
                body {
                    font-family: Arial, sans-serif;
                    max-width: 800px;
                    margin: 50px auto;
                    padding: 20px;
                    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                    color: white;
                }
                .container {
                    background: rgba(255, 255, 255, 0.1);
                    padding: 30px;
                    border-radius: 10px;
                    backdrop-filter: blur(10px);
                }
                h1 { margin-top: 0; }
                a {
                    display: inline-block;
                    margin: 10px 5px;
                    padding: 10px 20px;
                    background: white;
                    color: #667eea;
                    text-decoration: none;
                    border-radius: 5px;
                    font-weight: bold;
                }
                a:hover {
                    background: #f0f0f0;
                }
                .info {
                    background: rgba(255, 255, 255, 0.2);
                    padding: 15px;
                    border-radius: 5px;
                    margin: 20px 0;
                }
            </style>
        </head>
        <body>
            <div class="container">
                <h1>🚀 DevOps Stack Sample Application</h1>
                <p>Welcome to the sample application with Keycloak SSO integration!</p>
                
                <div class="info">
                    <h3>Available Endpoints:</h3>
                    <ul>
                        <li><strong>GET /</strong> - This page (public)</li>
                        <li><strong>GET /health</strong> - Health check (public)</li>
                        <li><strong>GET /login</strong> - Login with Keycloak</li>
                        <li><strong>GET /protected</strong> - Protected resource (requires authentication)</li>
                        <li><strong>GET /profile</strong> - User profile (requires authentication)</li>
                        <li><strong>GET /logout</strong> - Logout</li>
                    </ul>
                </div>
                
                <div>
                    <a href="/login">🔐 Login with Keycloak</a>
                    <a href="/protected">🔒 Access Protected Resource</a>
                    <a href="/docs">📚 API Documentation</a>
                </div>
            </div>
        </body>
    </html>
    """)


@app.get("/health")
async def health():
    """Health check endpoint"""
    return {"status": "healthy", "service": "sample-app"}


@app.get("/login")
async def login(request: Request):
    """Initiate OAuth login flow"""
    redirect_uri = request.url_for('auth_callback')
    return await oauth.keycloak.authorize_redirect(request, redirect_uri)


@app.get("/auth/callback")
async def auth_callback(request: Request):
    """OAuth callback endpoint"""
    try:
        token = await oauth.keycloak.authorize_access_token(request)
        user = token.get('userinfo')
        if user:
            request.session['user'] = dict(user)
        return RedirectResponse(url='/profile')
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Authentication failed: {str(e)}")


@app.get("/logout")
async def logout(request: Request):
    """Logout endpoint"""
    request.session.pop('user', None)
    return RedirectResponse(url='/')


@app.get("/protected")
async def protected(user: dict = Depends(get_current_user)):
    """Protected endpoint - requires authentication"""
    return {
        "message": "This is a protected resource",
        "user": user.get('preferred_username', 'Unknown'),
        "authenticated": True
    }


@app.get("/profile")
async def profile(request: Request, user: dict = Depends(get_current_user)):
    """User profile page"""
    user_info = f"""
    <html>
        <head>
            <title>User Profile</title>
            <style>
                body {{
                    font-family: Arial, sans-serif;
                    max-width: 800px;
                    margin: 50px auto;
                    padding: 20px;
                    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                    color: white;
                }}
                .container {{
                    background: rgba(255, 255, 255, 0.1);
                    padding: 30px;
                    border-radius: 10px;
                    backdrop-filter: blur(10px);
                }}
                h1 {{ margin-top: 0; }}
                .profile-info {{
                    background: rgba(255, 255, 255, 0.2);
                    padding: 15px;
                    border-radius: 5px;
                    margin: 20px 0;
                }}
                a {{
                    display: inline-block;
                    margin: 10px 5px;
                    padding: 10px 20px;
                    background: white;
                    color: #667eea;
                    text-decoration: none;
                    border-radius: 5px;
                    font-weight: bold;
                }}
                a:hover {{
                    background: #f0f0f0;
                }}
            </style>
        </head>
        <body>
            <div class="container">
                <h1>👤 User Profile</h1>
                <div class="profile-info">
                    <h3>Authenticated User Information:</h3>
                    <ul>
                        <li><strong>Username:</strong> {user.get('preferred_username', 'N/A')}</li>
                        <li><strong>Email:</strong> {user.get('email', 'N/A')}</li>
                        <li><strong>Name:</strong> {user.get('name', 'N/A')}</li>
                        <li><strong>Subject:</strong> {user.get('sub', 'N/A')}</li>
                    </ul>
                </div>
                <div>
                    <a href="/">🏠 Home</a>
                    <a href="/protected">🔒 Protected Resource</a>
                    <a href="/logout">🚪 Logout</a>
                </div>
            </div>
        </body>
    </html>
    """
    return HTMLResponse(content=user_info)


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
