Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
           ENV.fetch("GOOGLE_CLIENT_ID"),
           ENV.fetch("GOOGLE_CLIENT_SECRET"),
           {
             scope: [
               "email",
               "profile",
               # Gmail
               "https://www.googleapis.com/auth/gmail.readonly",      # read emails
               "https://www.googleapis.com/auth/gmail.modify",        # mark as read/unread, add labels
               "https://www.googleapis.com/auth/gmail.send",          # send emails
               "https://www.googleapis.com/auth/gmail.metadata",      # message metadata
               # Calendar
               "https://www.googleapis.com/auth/calendar",            # full read/write access
               "https://www.googleapis.com/auth/calendar.events",     # read/write events
               "https://www.googleapis.com/auth/calendar.readonly"    # optional, for read-only
             ].join(','),
             access_type: "offline",  # needed to get refresh token
             prompt: "consent"        # force consent to get refresh token
           }
end

# Make sure OmniAuth knows Devise uses /users/auth
OmniAuth.config.path_prefix = '/users/auth'

# Devise by default uses GET for callbacks
OmniAuth.config.allowed_request_methods = [:get]
