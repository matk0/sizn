# Google OAuth Setup Guide

This application uses **Google Identity Services** (the modern 2025 approach) for Google Sign-In authentication.

## 🔧 Setup Instructions

### 1. Google Cloud Console Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create or select your project
3. **Enable APIs**:
   - Go to "APIs & Services" > "Library"
   - Enable "Google Identity API" (not Google+ API)
4. **Create OAuth 2.0 Credentials**:
   - Go to "APIs & Services" > "Credentials" 
   - Click "Create Credentials" > "OAuth 2.0 Client IDs"
   - Choose "Web application"
   - Add **Authorized redirect URIs**:
     - Development: `http://localhost:3000/auth/google/callback`
     - Production: `https://yourdomain.com/auth/google/callback`
   - Copy the **Client ID** and **Client Secret**

### 2. Local Development Setup

You have two options for local development:

#### Option A: Environment Variables (Recommended)

Create a `.env` file in the project root:

```bash
cp .env.example .env
```

Edit `.env` and add your credentials:

```bash
GOOGLE_CLIENT_ID=your_google_client_id_here
GOOGLE_CLIENT_SECRET=your_google_client_secret_here
```

#### Option B: Rails Credentials (Alternative)

```bash
EDITOR="nano" rails credentials:edit
```

Add or update:
```yaml
google:
  client_id: your_google_client_id_here
  client_secret: your_google_client_secret_here
```

**Note**: Environment variables take priority over Rails credentials. This ensures consistency with production deployment via Kamal.

### 3. Production Setup with Kamal

Add the credentials to your 1Password vault under `mitochondriac.app/Production`:

- `GOOGLE_CLIENT_ID` - Your Google OAuth Client ID
- `GOOGLE_CLIENT_SECRET` - Your Google OAuth Client Secret

The Kamal deployment will automatically fetch these from 1Password.

### 4. Test the Setup

1. Start your Rails server: `rails server`
2. Visit the login page: `http://localhost:3000/users/sign_in`
3. You should see a Google Sign-In button
4. Click it to test the OAuth flow

## 🚀 Features

- ✅ **Modern Google Identity Services API** (2025 best practices)
- ✅ **One Tap Sign-In** for better UX
- ✅ **Automatic fallback** to legacy omniauth if needed
- ✅ **Secure JWT token verification**
- ✅ **GDPR compliant** user creation
- ✅ **Slovak localization** for error messages
- ✅ **Kamal deployment ready**

## 🔒 Security Features

- CSRF protection with Rails authenticity tokens
- JWT token verification on server-side
- Secure session management
- No credentials stored in code or git

## 🧪 Testing

The implementation includes comprehensive tests for:
- Invalid token handling
- Missing configuration detection
- User creation and linking
- Error scenarios

## 📝 How It Works

1. **Frontend**: Google Identity Services JavaScript loads the modern sign-in button
2. **User clicks**: Google handles the OAuth flow and returns a JWT token
3. **Backend**: Rails verifies the JWT token and creates/signs in the user
4. **Fallback**: If modern API fails, falls back to legacy omniauth flow

## 🔧 Configuration Details

The app supports credentials from:
- **Environment variables**: `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`
- **Rails credentials**: `rails credentials:edit`
- **Kamal secrets**: Managed via 1Password integration

Both the modern Google Identity Services and legacy omniauth use the same credentials for seamless compatibility.