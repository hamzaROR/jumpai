# JumpAI – AI Agent for Financial Advisors

## Overview

**JumpAI** is an AI-powered assistant designed for financial advisors. It provides a ChatGPT-like interface that can understand client context from Gmail, Google Calendar, and HubSpot CRM, and perform tasks on behalf of the user.

The system allows financial advisors to interact with their data intelligently, get answers to context-specific questions, and automate routine tasks such as scheduling meetings or updating client records.

This project is built with **Ruby on Rails 8** and leverages OAuth integrations with Google and HubSpot. It has a fully interactive frontend chat interface and demonstrates AI-powered reasoning over a user's emails, calendar events, and CRM context.

---

## Features

### 1. User Authentication

- **Google OAuth**
  - Users can log in via Google.
  - Permissions requested:
    - Gmail read/write
    - Google Calendar read/write
    - User email profile
- **HubSpot OAuth**
  - Users can link their HubSpot CRM account.
  - Permissions requested:
    - Contacts read/write
    - Notes read/write
    - CRM object access for tasks

### 2. Data Import

- **Gmail Emails**
  - Fetches user emails via Google API.
  - Stores emails in the database for context retrieval.
- **Google Calendar Events**
  - Imports events for scheduling and context.
- **HubSpot Contacts and Notes**
  - Imports contacts and notes for AI context.
- **Contextual Data Usage**
  - AI agent uses this imported data to answer questions and perform tasks.
  - Examples:
    - Find the last email sent to a client
    - Summarize client notes

### 3. AI Agent Functionality

- Chat interface similar to ChatGPT.
- Capabilities:
  - **Answer questions using imported data**
    - Example: “What was the last email sent to John Smith?”
    - Example: “Summarize recent notes for Sara Adams.”
  - **Perform actions**
    - Schedule Google Calendar events.
    - Create events or tasks in HubSpot.
    - Automate tasks based on AI understanding.
- Current implementation:
  - Uses **Groq AI** for AI responses.
  - For RAG functionality, all data is fetched directly from the database.
  - No external embeddings or vector-based similarity search is used in the current free deployment.

### 4. Frontend Chat Interface

- Fully responsive and interactive UI.
- Users can ask questions or give commands.
- Messages are displayed in a conversation view.
- Commands such as creating calendar events or updating HubSpot records are executed in real-time.

---

## System Architecture

1. **Frontend (Hotwire / Turbo / Stimulus)**
   - Handles chat UI.
   - Sends user queries to Rails backend.
2. **Backend (Rails 8)**
   - Handles OAuth flows for Google and HubSpot.
   - Stores emails, calendar events, contacts, and notes.
   - Executes AI queries via Groq API.
   - Performs actions such as creating calendar events or updating HubSpot records.
3. **Database (PostgreSQL)**
   - Stores:
     - User records
     - Emails
     - Calendar events
     - HubSpot contacts and notes
     - Chat history and tasks
4. **AI Layer**
   - Groq AI is used to provide AI responses.
   - Contextual data is passed directly to the AI without embeddings for free deployment.

> ⚠️ Note: Redis and PGVector are currently not implemented due to free deployment limitations. All task management and data retrieval are handled directly in Rails and frontend logic.

---

## Models Overview

| Model         | Purpose |
|---------------|---------|
| `User`        | Stores user info and OAuth credentials for Google and HubSpot |
| `Email`       | Stores emails fetched from Gmail |
| `Event`       | Stores Google Calendar events |
| `Contact`     | Stores HubSpot contacts and notes |
| `Task`        | Stores actionable tasks for the AI agent |
| `Instruction` | Stores ongoing instructions or rules provided by the user |

---

## Key Workflows

### 1. Import Workflow

1. User signs in with Google and HubSpot.
2. Emails, calendar events, and HubSpot contacts/notes are imported.
3. Imported data is stored in the database for context retrieval.

### 2. Chat Workflow

1. User types a query or command in the chat interface.
2. Backend receives the message and sends relevant context along with the message to Groq AI.
3. AI responds with:
   - Textual answer based on imported data
   - Instructions to perform tasks (if applicable)
4. If the AI instructs a task, Rails executes it (e.g., create a calendar event, send an email, update HubSpot contact).

### 3. Task Execution

- Tasks such as creating events or adding contacts are executed immediately.
- Future versions can include task persistence with Redis for queued/background execution.

---

## Deployment

- Hosted on **JumpAI** for free deployment.
- Full Rails backend + PostgreSQL.
- Frontend handles dynamic chat interface.
- OAuth callbacks are configured for Google and HubSpot.
- Groq AI is integrated for chat responses.

> ⚠️ Note: Free deployment limits some features:
> - No background jobs (Redis not used)
> - No vector-based embeddings for RAG
> - Tasks are executed synchronously on request

---

## Future Improvements

1. **Add Redis + Sidekiq**
   - For background jobs, queued tasks, and long-running workflows.
2. **PGVector / RAG**
   - Implement embeddings for better semantic search over emails, notes, and contacts.
3. **AI Proactivity**
   - Monitor Gmail/Calendar/HubSpot for new events and automatically suggest actions.
4. **Multi-user support**
   - Enable concurrent usage and personalized AI experiences per user.

---

## Getting Started (Developer Notes)

- Rails 8 backend
- PostgreSQL database
- OAuth credentials required for Google and HubSpot
- Groq AI key required for chat responses
- Hotwire/Turbo frontend for chat interface

---

## Contributing

This project is a prototype for JumpAI’s AI assistant. Contributions are welcome to:

- Improve AI reasoning  
- Implement RAG using vector embeddings  
- Add background task processing  
- Enhance frontend UI/UX  

---

## Summary

JumpAI is a fully functional AI agent system for financial advisors, providing:

- Chat interface with AI reasoning  
- Context-aware responses from Gmail, Google Calendar, and HubSpot  
- Task execution on behalf of the user  
- OAuth integration for secure access  

It demonstrates how AI can automate and enhance workflows for financial professionals in a real-world deployment scenario.
