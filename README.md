# AI Code Review Bot

A GitHub App built with Spring Boot that performs intelligent code reviews on Java/Spring Boot projects, identifying common anti-patterns, security issues, and best practices violations.

## Features

- **GitHub Webhook Integration**: Listens to pull request events and automatically reviews changed Java files
- **Spring Boot Expertise**: Specialized detection for:
  - JPA N+1 query problems
  - Missing `@Transactional` on write operations
  - `@RestController` without `@Valid` on request bodies
  - Hardcoded credentials or secrets
  - Missing exception handling
  - Spring Boot misconfiguration
- **AI-Powered Analysis**: Uses OpenAI/Claude with Spring AI for intelligent code review
- **GitHub PR Comments**: Posts structured review feedback directly on PRs with severity levels
- **Async Processing**: Non-blocking webhook handling with `@Async`
- **REST API**: OpenAPI/Swagger documentation included

## Tech Stack

- **Framework**: Spring Boot 3.3.0
- **Language**: Java 21
- **Database**: PostgreSQL 16
- **AI**: Spring AI + OpenAI API
- **GitHub API**: Kohsuke GitHub API Library
- **Build**: Maven
- **Containerization**: Docker & Docker Compose

## Prerequisites

- Java 21+
- Maven 3.9+
- PostgreSQL 16 (or use Docker)
- GitHub App credentials
- OpenAI API key

## Project Structure

```
src/
├── main/
│   ├── java/ke/co/chamaledger/ai_code_review_bot/
│   │   ├── AiCodeReviewBotApplication.java         # Main Spring Boot entry point
│   │   ├── config/                                 # Configuration classes
│   │   ├── controller/                             # REST controllers
│   │   ├── service/                                # Business logic
│   │   ├── model/                                  # Entity & DTO models
│   │   └── repository/                             # Data access layer
│   └── resources/
│       ├── application.properties                  # Configuration
│       └── db/migration/                           # Flyway migrations (optional)
└── test/
    └── java/ke/co/chamaledger/ai_code_review_bot/ # Unit & integration tests
```

## Quick Start

### Local Development

1. **Clone and setup**:
   ```bash
   cd /home/baro/Documents/Ai_code_review_bot
   cp .env.example .env
   ```

2. **Edit `.env` with your GitHub App and OpenAI credentials**:
   ```bash
   nano .env
   ```

3. **Start PostgreSQL** (using Docker):
   ```bash
   docker-compose up -d postgres
   ```

4. **Build and run**:
   ```bash
   mvn clean install
   mvn spring-boot:run
   ```

5. **Access the API**:
   - API Docs: http://localhost:8080/swagger-ui.html
   - Health: http://localhost:8080/actuator/health

### Docker Deployment

1. **Start all services**:
   ```bash
   docker-compose up --build
   ```

2. **View logs**:
   ```bash
   docker-compose logs -f app
   ```

3. **Stop services**:
   ```bash
   docker-compose down
   ```

## Configuration

### Environment Variables

Create a `.env` file (or use `.env.example` as template):

```env
SPRING_AI_OPENAI_API_KEY=sk-...
SPRING_AI_OPENAI_CHAT_OPTIONS_MODEL=gpt-4-turbo
GITHUB_APP_ID=123456
GITHUB_APP_PRIVATE_KEY=-----BEGIN PRIVATE KEY-----...
GITHUB_APP_WEBHOOK_SECRET=your_webhook_secret
```

### GitHub App Setup

1. Go to Settings → Developer settings → GitHub Apps → New GitHub App
2. Configure webhook URL: `https://your-domain.com/github/webhook`
3. Enable permissions:
   - Read-only: `contents`, `pull_requests`
   - Read-write: `pull_request_reviews`
4. Subscribe to events: `pull_request`
5. Install the app on your repository

## API Endpoints

### Webhook
- `POST /github/webhook` - GitHub webhook handler for PR events

### Internal
- `GET /actuator/health` - Application health status
- `GET /actuator/metrics` - Application metrics

## Development

### Building

```bash
mvn clean package
```

### Testing

```bash
mvn test
```

### Running Tests with Database

```bash
mvn verify
```

### Code Quality

```bash
mvn spotbugs:check
mvn checkstyle:check
```

## Architecture

### Request Flow

```
GitHub PR Event
  ↓
POST /github/webhook (HMAC verified)
  ↓
GitHubService (fetch changed .java files)
  ↓
CodeReviewService (send to LLM with system prompt)
  ↓
Spring AI ChatClient (OpenAI API)
  ↓
Parse JSON response (issues with severity)
  ↓
GitHub REST API (post PR review comments)
  ↓
200 OK returned immediately (@Async processing)
```

### Key Services

- **GitHubService**: Fetches PR files from GitHub API
- **CodeReviewService**: Orchestrates LLM analysis
- **WebhookController**: Handles GitHub webhook events
- **SecurityConfig**: Verifies HMAC signatures

## Deployment

### Railway
1. Push to GitHub
2. Connect repo to Railway
3. Add environment variables
4. Deploy

### Render
1. Create new Web Service
2. Connect GitHub repo
3. Build command: `mvn clean package`
4. Start command: `java -jar target/ai-code-review-bot-*.jar`

### Docker Registry
```bash
docker build -t ai-code-review-bot .
docker tag ai-code-review-bot:latest your-registry/ai-code-review-bot:latest
docker push your-registry/ai-code-review-bot:latest
```

## Troubleshooting

### Webhook not triggering
- Verify GitHub App webhook URL is correct
- Check X-Hub-Signature-256 HMAC verification
- Review application logs: `docker-compose logs -f app`

### Database connection issues
- Ensure PostgreSQL is running: `docker-compose ps`
- Check DATABASE_URL configuration
- Verify credentials in `.env`

### OpenAI API errors
- Verify API key is valid
- Check rate limits
- Ensure correct model name (gpt-4-turbo, gpt-3.5-turbo, etc.)

## License

MIT

## Contributing

Pull requests welcome! Please follow Spring Boot conventions and add tests for new features.

## Support

For issues, questions, or feature requests, open a GitHub issue on this repository.

# AI_code_reviewer_bot
