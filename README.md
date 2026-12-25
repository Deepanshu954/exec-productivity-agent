# Executive Productivity Agent

A sales manager's promises are spread over meetings, emails, voice notes and a calendar, and they keep changing. This app brings them together: what is due, who is waiting, and what has already been settled elsewhere. Questions in plain English get an answer that names its sources.

**[Open the demo](https://exec-agent-rho.vercel.app)** · All people and companies in it are invented.

| Ask a question | See all promises |
| :--: | :--: |
| ![The question "What did I promise Raghav?" with an answer and its sources](docs/answer.png) | ![Two lists: own promises and what the team delivers, with their status](docs/commitments.png) |

## The hard part: sources that contradict each other

| Case | What the sources say | What the app shows |
| --- | --- | --- |
| Vendor list | Promised for Tuesday, then moved again by email | Overdue, delayed three times, Raghav is waiting |
| Campaign deck | Due on Thursday at 9:30, delivered at 8:00 | Done, not overdue |
| Client call | Moved by the client, then confirmed for Wednesday at 3 pm | On the calendar, nothing to do |
| Expense report | Delivered by Divya on Wednesday | Her part is done, the review is still open |
| Office lease | Has to be signed by Friday, nobody took it on | Critical, without an owner. The app does not guess one |

[Tests](backend/src/test/java/com/veridian/execagent/ExecAgentApplicationTests.java) check all five cases.

## How it is built

```mermaid
flowchart LR
    P["React page"] -->|"/api"| S["Spring Boot 3.3<br/>Java 21"]
    S --> D[("PostgreSQL<br/>or H2")]
    S -->|"question + all sources"| G["Gemini or OpenAI"]
    S -.->|"no key, or no answer"| R["Built-in answers"]
```

With an API key, the server sends the question and the sources to the model. Without a key, or if the model does not answer in time, fixed rules answer a set of known questions. Each answer says which of the two it came from.

## Run it

```bash
git clone https://github.com/Deepanshu954/exec-productivity-agent.git
cd exec-productivity-agent
docker compose up --build
```

Open <http://localhost:8080>. For answers from a model, start it with `AI_API_KEY=… docker compose up --build`.

To work on the code, run `mvn spring-boot:run` in `backend` and `npm ci && npm run dev` in the main folder, then open <http://localhost:5173>.

## Tests

```bash
cd backend && mvn test
```

## Limits

- The data is a fixed week in September 2026. There is no connection to a real mailbox or calendar.
- The status of each promise is stored with the demo data. The app does not find new promises in new emails.
- For answers from a model, the listed sources are chosen by the fixed rules, not by the model.
