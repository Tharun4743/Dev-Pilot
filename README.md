<div align="center">

# 💻 DevPilot — In-Browser Monaco IDE with Local Sandboxed Execution & Groq AI

### *7-Language Online Coding Workspace with Subprocess Execution, Live HTML/CSS Preview & Streaming AI Assistant*

[![Repository](https://img.shields.io/badge/GitHub-Tharun4743%2FDev--Pilot-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Tharun4743/Dev-Pilot)
[![React](https://img.shields.io/badge/Frontend-React_19-61DAFB?style=for-the-badge&logo=react&logoColor=black)](https://react.dev/)
[![FastAPI](https://img.shields.io/badge/Backend-FastAPI_0.111-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![Monaco](https://img.shields.io/badge/Editor-Monaco_Editor_4.6-007ACC?style=for-the-badge&logo=visualstudiocode&logoColor=white)](https://microsoft.github.io/monaco-editor/)
[![Groq](https://img.shields.io/badge/AI-Groq_Llama_3.3_70B-F55036?style=for-the-badge)](#)
[![Docker](https://img.shields.io/badge/Container-Docker_%2B_Render-2496ED?style=for-the-badge&logo=docker&logoColor=white)](Dockerfile)

[Repository](https://github.com/Tharun4743/Dev-Pilot) • [IEEE Report](REPORT.pdf) • [Dockerfile](Dockerfile) • [Render Config](render.yaml) • [Env Template](.env.example) • [License](LICENSE.md)

</div>

---

## 1. 📌 Problem Statement & Context

Students, interview candidates, and developers testing polyglot snippets need an immediate coding environment without spinning up heavyweight IDEs or managing scattered compiler toolchains:

1. **Local Toolchain Setup Overhead**: Switching between `gcc`, `g++`, `javac`, Python, Node.js, and static web servers slows quick prototyping, classroom labs, and algorithm practice.
2. **Slow Block-Buffered AI Code Feedback**: Traditional web editors require leaving the workspace or waiting for full blocking HTTP responses before displaying code reviews, fixes, or refactors.
3. **Lack of Integrated Multi-Mode Output**: Pure terminal runners cannot render HTML/CSS DOM layouts, while basic HTML sandboxes cannot compile C, C++, or Java binaries.

---

## 2. 🔍 Existing Solutions & Critical Gaps

| Evaluation Dimension | Browser-Only Code Playgrounds | Cloud-Only Paid Sandboxes | **DevPilot IDE** |
| :--- | :--- | :--- | :--- |
| **Compiled Language Support** | ❌ JS / HTML / CSS only | ⚠️ Rate-limited third-party queues | ✅ **Self-hosted local subprocess execution for Python, C, C++, Java & JavaScript** |
| **Web UI Preview** | ✅ Basic iframe | ⚠️ Often separated from code runner | ✅ **Integrated live sandboxed `iframe` preview for HTML & CSS** |
| **Streaming AI Code Assistant** | ❌ None | ❌ Paywalled completions | ✅ **Real-time SSE streaming via Groq (`llama-3.3-70b-versatile`) with 5 actions + `"AI Write"`** |
| **Deployment Simplicity** | ⚠️ Separate services | ❌ Complex container orchestration | ✅ **Single unified multi-stage Docker container (`Node 20` + `Python 3.11` + `gcc/g++/jdk`)** |

### ⚠️ Critical Limitations of Existing Alternatives:

- **External Runner Latency & Downtime**: Relying on third-party public execution APIs introduces unpredictable rate limits and downtime compared to self-contained container compilers.
- **Non-Streaming Feedback Delays**: Waiting for complete AI responses stalls debugging iterations on complex compiler errors.

---

## 3. 💡 Proposed Solution & Architectural Innovation

**DevPilot** pairs a **React 19 + Monaco Editor (`@monaco-editor/react ^4.6.0`)** client with a **FastAPI (`0.111.0`)** execution & SSE proxy server:

- **Self-Contained Local Subprocess Runner (`POST /api/execute/run`)**: Compiles and executes **Python, C (`gcc`), C++ (`g++`), Java (`javac` + `java`), and JavaScript (`node`)** inside isolated `tempfile.TemporaryDirectory()` workspaces with a strict **15-second timeout**, **512 KB source size limit**, and **100 KB stdout cap** (no external Piston API dependency).
- **Live Sandboxed HTML/CSS Iframe Preview**: Renders HTML and CSS changes instantaneously inside an isolated browser `iframe` panel alongside the `ResizableTerminal`.
- **Groq SSE Streaming AI Panel (`POST /api/execute/analyze-stream`)**: Streams Server-Sent Events (`text` chunks and `[DONE]`) from Groq (`https://api.groq.com/openai/v1/chat/completions`, default `llama-3.3-70b-versatile`) across five actions: **`Analyze Code`**, **`Fix Code`**, **`Explain Code`**, **`Optimize Code`**, and toolbar **`"AI Write"` (`Generate Code`)**.
- **Ergonomic IDE UX**: Dark/light themes, font size controls, bracket matching, minimap, exit code & execution timer telemetry, and `Ctrl + Enter` instant run.

---

## 4. ⚙️ Technical Approach & System Architecture

### 📐 High-Level Architectural Flowchart:

```mermaid
graph TD
    subgraph Client ["React 19 + Vite 6 + Tailwind v4 IDE (`client/pages/IDE.tsx`)"]
        Monaco["Monaco Editor (`@monaco-editor/react`)"] -->|"HTML / CSS"| Iframe["Sandboxed Browser Iframe Preview"]
        Monaco -->|"Run (`Ctrl + Enter`)"| ExecReq["Execution Request"]
        Monaco -->|"Analyze / Fix / Explain / Optimize / AI Write"| AIReq["AI Action Request"]
        Term["ResizableTerminal & DevPilotPanel"]
    end

    subgraph Server ["FastAPI 0.111 + Uvicorn 0.30 (`server/app/main.py`, `:8000`)"]
        RunRoute["`POST /api/execute/run` (`server/api/routes/execute.py`)"] --> TempDir["`tempfile.TemporaryDirectory()` (15s Timeout, 512 KB Src / 100 KB Out)"]
        TempDir --> Toolchains["Local `python` / `node` / `gcc` / `g++` / `javac` + `java`"]
        StreamRoute["`POST /api/execute/analyze-stream` (SSE Proxy)"]
    end

    subgraph External ["LLM Inference API"]
        Groq["Groq OpenAI-Compatible Chat API (`llama-3.3-70b-versatile`)"]
    end

    ExecReq --> RunRoute --> Term
    AIReq --> StreamRoute --> Groq
    StreamRoute -->|"SSE Tokens -> `[DONE]`"| Term
```

| Subsystem | Stack & Configuration | Notes |
| :--- | :--- | :--- |
| **Frontend IDE** | React `^19.0.0`, TypeScript `^5.5.4`, Vite `^6.0.0`, Tailwind CSS `^4.0.0`, `@monaco-editor/react ^4.6.0`, `lucide-react` | `Ctrl + Enter` shortcut; Vite `:5173` proxies `/api` to `:8000` in dev |
| **Execution Backend** | Python `3.11`, FastAPI `0.111.0`, Uvicorn `0.30.1`, Pydantic `2.7.4`, `pydantic-settings 2.3.4`, `httpx 0.27.0` | Serves SPA `dist/` via `GET /{full_path:path}` + `GET /health` in production |
| **Execution Bounds** | `subprocess.run` inside `TemporaryDirectory()` | 15s timeout, 512 KB source cap, 100 KB stdout cap; zero database required |
| **Supported Languages** | Python, C, C++, Java, JavaScript (Server); HTML, CSS (Browser Iframe) | Verified in [`server/api/routes/execute.py`](server/api/routes/execute.py) |
| **Container & Cloud** | Multi-stage [`Dockerfile`](Dockerfile) & [`render.yaml`](render.yaml) | Node 20 builds frontend `dist/`; Python 3.11-slim + `gcc`, `g++`, `default-jdk`, Node 20 serves `:8000` |

### 🔄 End-to-End Operational Lifecycle Workflow:

```mermaid
flowchart LR
    Write["1. Write Code or Trigger AI Write"] --> Run["2. Press `Ctrl + Enter` to Execute"]
    Run --> Sandbox["3. Isolate in Temp Dir (15s Timeout)"]
    Sandbox --> Output["4. Stream AI Diagnostics or Terminal Output"]
```

1. **Author or Generate Code**: Edit code in Monaco or click `"AI Write"` (`Generate Code`) to stream boilerplate directly from Groq.
2. **Execute & Inspect**: Press `Ctrl + Enter` to dispatch Python/C/C++/Java/JS code to `POST /api/execute/run` (or live-render HTML/CSS in the preview iframe), viewing exit status and execution duration in `ResizableTerminal`.
3. **Stream AI Diagnostics**: Select `Analyze Code`, `Fix Code`, `Explain Code`, or `Optimize Code` to receive token-by-token SSE guidance in `DevPilotPanel`.

### ⚡ Quickstart & Local Setup:

```bash
# 1. Install Frontend Dependencies
npm install

# 2. Install Backend Dependencies (ensure python, node, gcc, g++, javac are on PATH)
pip install -r requirements.txt

# 3. Configure Environment (.env.example -> .env)
cp .env.example .env
# Set GROQ_API_KEY, optional GROQ_MODEL (default llama-3.3-70b-versatile), PORT, CORS_ORIGINS

# 4. Terminal 1 — Start FastAPI Backend (http://localhost:8000)
uvicorn server.app.main:app --reload --port 8000

# 5. Terminal 2 — Start Vite Dev Server (http://localhost:5173)
npm run dev
```

For production on Render, connect your fork via [`render.yaml`](render.yaml) (uses [`Dockerfile`](Dockerfile)) and configure `GROQ_API_KEY` in the Render environment settings.

---

## 5. 📈 Quantifiable Impact & Measurable Benefits

- **Predictable Resource Guardrails**: Hard-bounded `15s` execution timeouts, `512 KB` source caps, and `100 KB` output limits prevent infinite loops from stalling the execution container.
- **Single-Origin Production Serving**: FastAPI serves the compiled Vite `dist/` bundle alongside `/api/execute/*`, eliminating cross-origin latency in Docker and Render deployments.
- **Token-by-Token SSE Feedback**: Direct `httpx` Server-Sent Events streaming minimizes perceived latency for AI code explanations and fixes.
- **Zero Database Overhead**: Stateless execution and AI proxying eliminate database provisioning and migration complexity.

---

## 6. 🚀 Feasibility, Operational Viability & Scalability

- **Self-Contained Docker Toolchain**: The multi-stage [`Dockerfile`](Dockerfile) installs `gcc`, `g++`, `default-jdk`, Node 20, and Python 3.11 inside one reproducible image listening on port `8000`.
- **Configurable Inference Backend**: Swap Groq models cleanly via the `GROQ_MODEL` environment variable without recompiling frontend assets.
- **Lightweight Architecture**: Keeps runtime state stateless per HTTP request, allowing straightforward horizontal scaling behind Render load balancers.

---

## 7. 👨‍💻 Engineering Author

<table border="0" itemscope itemtype="https://schema.org/Person">
  <tr>
    <td width="130" align="center" valign="middle">
      <img src="https://github.com/Tharun4743.png" width="105" style="border-radius: 6px;" alt="Tharunkumar K — Full Stack Developer & AI Systems Engineer at V.S.B. Engineering College" title="Tharunkumar K — V.S.B. Engineering College (VSBEC)" itemprop="image" />
    </td>
    <td>
      <h3 itemprop="name">Tharunkumar K</h3>
      <p>
        <b itemprop="jobTitle">Full-Stack Systems Engineer &amp; AI/ML Developer</b> | <b>V.S.B. Engineering College (VSBEC)</b><br/>
        🎓 <b>B.Tech in Information Technology</b> — <b>V.S.B. Engineering College, Karur</b> (Batch 2024–2028)<br/>
        💼 <b>Full-Stack Engineering Intern</b> — <b>Neura Global</b> (Certificate ID: <code>NG/SIP/2026/015</code>) · <b>Software Intern</b> — <b>Infosys Springboard</b><br/>
        🏆 <b>1st Place Winner</b> — <b>Code Thugs 2K26</b> | 🥉 <b>3rd Prize</b> — <b>Neural Minds AI/ML Hackathon</b><br/>
        🇮🇳 <b>National Finalist</b> — <b>Odoo × NMIT 2026 &amp; India Innovates 2026</b> | 🚀 <b>SIH 2025 &amp; 2026 Top 50 Nominee</b>
      </p>
      <p>
        🚀 <b>Flagship Engineering Systems:</b><br/>
        • ⚡ <b>GOAT Code Editor (GOAT-CE)</b> — Real-Time Collaborative Web IDE, WebRTC Voice Mesh &amp; AI &nbsp;<a href="https://github.com/Tharun4743/GOAT-CE"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>&nbsp;<a href="https://goatcode-editor.onrender.com"><img src="https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=vercel&logoColor=white" alt="Live Demo" /></a><br/>
        • 🏛️ <b>VSBEC IT Vault (TaskManager)</b> — Institutional Task Governance, Coding Sandbox &amp; LeetCode/GitHub Sync &nbsp;<a href="https://github.com/Tharun4743/taskmanager"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>&nbsp;<a href="https://taskmanagervsbec.vercel.app/"><img src="https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=vercel&logoColor=white" alt="Live Demo" /></a><br/>
        • 🔍 <b>FINDORA AI</b> — 6-Signal Campus Lost &amp; Found Intelligence Network &amp; Telegram Bot &nbsp;<a href="https://github.com/Tharun4743/findora-ai"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>&nbsp;<a href="https://findoravsbec.vercel.app"><img src="https://img.shields.io/badge/Live_Demo-10B981?style=flat-square&logo=vercel&logoColor=white" alt="Live Demo" /></a><br/>
        • 🧠 <b>TK-Vault (AURA)</b> — Sovereign Document Intelligence &amp; Air-Gapped Local RAG Engine &nbsp;<a href="https://github.com/Tharun4743/TK-Vault"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a><br/>
        • 🛡️ <b>SecureMailScope</b> — AI-Assisted Cryptographic Email Security Posture Engine &amp; MV3 Extension &nbsp;<a href="https://github.com/Tharun4743/SecureMailScope"><img src="https://img.shields.io/badge/Code-181717?style=flat-square&logo=github&logoColor=white" alt="Code" /></a>
      </p>
      <p>
        <a href="https://tharunkumark4743.netlify.app/"><img src="https://img.shields.io/badge/Portfolio-0284c7?style=flat-square&logo=googlechrome&logoColor=white" alt="Portfolio" /></a>&nbsp;
        <a href="https://github.com/Tharun4743"><img src="https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" /></a>&nbsp;
        <a href="https://www.linkedin.com/in/tharunkumark4743"><img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>&nbsp;
        <a href="https://leetcode.com/u/Tharunkumar__K/"><img src="https://img.shields.io/badge/LeetCode-FFA116?style=flat-square&logo=leetcode&logoColor=white" alt="LeetCode" /></a>&nbsp;
        <a href="mailto:tharunkumark42007@gmail.com"><img src="https://img.shields.io/badge/Email-EA4335?style=flat-square&logo=gmail&logoColor=white" alt="Email" /></a>
      </p>
    </td>
  </tr>
</table>

---

## 8. 🔒 License

Governed by the [Proprietary License](LICENSE.md) (*Copyright © 2024–2026 Tharunkumar K — All Rights Reserved*). Upstream collaborator repository: [Sanjay105688/DevPilot](https://github.com/Sanjay105688/DevPilot).

<!-- =========================================================================
   SEO & RECRUITER METADATA
   Project: DevPilot AI — Monaco Online IDE & FastAPI Subprocess Runner
   Author/Collaborator: Tharunkumar K (Tharun4743) & Sanjay S
========================================================================= -->
