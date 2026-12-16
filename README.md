<div align="center">

# 💻 DevPilot

**High-speed browser code playground with Monaco Editor, isolated multi-language subprocess execution, live HTML/CSS preview, and streaming Groq LLaMA 3 AI analysis.**

[![Repository](https://img.shields.io/badge/GitHub-Tharun4743%2FDev--Pilot-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Tharun4743/Dev-Pilot)
[![React](https://img.shields.io/badge/Frontend-React_19-61DAFB?style=for-the-badge&logo=react&logoColor=black)](https://react.dev/)
[![FastAPI](https://img.shields.io/badge/Backend-FastAPI_0.111-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![Monaco](https://img.shields.io/badge/Editor-Monaco_Editor_4.6-007ACC?style=for-the-badge&logo=visualstudiocode&logoColor=white)](https://microsoft.github.io/monaco-editor/)
[![Groq](https://img.shields.io/badge/AI-Groq_Llama_3.3_70B-F55036?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/License-Proprietary-181717?style=for-the-badge)](LICENSE.md)

</div>

---

## Visual Preview

DevPilot provides a unified split-pane browser IDE combining **Monaco Editor** (`@monaco-editor/react`), a **ResizableTerminal** with execution telemetry, a **live sandboxed `iframe` preview** for HTML/CSS, and a **DevPilotPanel** for real-time Server-Sent Events (SSE) AI code diagnostics.

---

## Existing Solutions & Critical Gaps

| Evaluation Dimension | Browser-Only Playgrounds | Cloud-Only Paid Sandboxes | **DevPilot** |
| :--- | :--- | :--- | :--- |
| **Compiled Language Support** | JS / HTML / CSS only | Rate-limited third-party queues | **Self-hosted subprocess execution for Python, C, C++, Java & JavaScript** |
| **Web UI Preview** | Basic iframe | Often separated from code runner | **Integrated live sandboxed `iframe` preview for HTML & CSS** |
| **Streaming AI Code Assistant** | None | Paywalled completions | **Real-time SSE streaming via Groq (`llama-3.3-70b-versatile`)** |
| **Deployment Simplicity** | Separate services | Complex container orchestration | **Single unified multi-stage Docker container (`Node 20` + `Python 3.11` + `gcc/g++/jdk`)** |

- **External Runner Latency & Downtime**: Relying on third-party public execution APIs introduces unpredictable rate limits and downtime compared to self-contained container compilers.
- **Non-Streaming Feedback Delays**: Waiting for complete blocking HTTP AI responses stalls debugging iterations on compiler errors.

---

## Proposed Solution

**DevPilot** pairs a **React 19 + Monaco Editor (`@monaco-editor/react ^4.6.0`)** client with a **FastAPI (`0.111.0`)** execution and SSE proxy server:

- **Self-Contained Local Subprocess Runner (`POST /api/execute/run`)**: Compiles and executes **Python, C (`gcc`), C++ (`g++`), Java (`javac` + `java`), and JavaScript (`node`)** inside isolated `tempfile.TemporaryDirectory()` workspaces with a strict **15-second timeout**, **512 KB source size limit**, and **100 KB stdout cap**.
- **Live Sandboxed HTML/CSS Iframe Preview**: Renders HTML and CSS changes instantaneously inside an isolated browser `iframe` panel alongside the `ResizableTerminal`.
- **Groq SSE Streaming AI Panel (`POST /api/execute/analyze-stream`)**: Streams Server-Sent Events (`text` chunks and `[DONE]`) from Groq (`llama-3.3-70b-versatile`) across five actions: **Analyze Code**, **Fix Code**, **Explain Code**, **Optimize Code**, and toolbar **AI Write (Generate Code)**.

---

## Technical Approach & System Architecture

```mermaid
flowchart TD
    subgraph Client ["React 19 + Vite 6 + Tailwind v4 IDE"]
        Monaco["Monaco Editor (@monaco-editor/react)"] -->|"HTML / CSS"| Iframe["Sandboxed Browser Iframe Preview"]
        Monaco -->|"Run (Ctrl + Enter)"| ExecReq["Execution Request"]
        Monaco -->|"Analyze / Fix / Explain / Optimize / AI Write"| AIReq["AI Action Request"]
        Term["ResizableTerminal & DevPilotPanel"]
    end

    subgraph Server ["FastAPI 0.111 + Uvicorn 0.30"]
        RunRoute["POST /api/execute/run"] --> TempDir["tempfile.TemporaryDirectory (15s Timeout, 512 KB Src / 100 KB Out)"]
        TempDir --> Toolchains["Local python / node / gcc / g++ / javac + java"]
        StreamRoute["POST /api/execute/analyze-stream (SSE Proxy)"]
    end

    subgraph External ["LLM Inference API"]
        Groq["Groq OpenAI-Compatible Chat API (llama-3.3-70b-versatile)"]
    end

    ExecReq --> RunRoute --> Term
    AIReq --> StreamRoute --> Groq
    StreamRoute -->|"SSE Tokens -> DONE"| Term
```

---

## Key Features

- **7-Language Workspace**: Supports server-side execution for **Python, C, C++, Java, and JavaScript**, plus instant client-side `iframe` rendering for **HTML and CSS**.
- **Isolated Subprocess Sandboxing**: Executes code inside ephemeral `tempfile.TemporaryDirectory()` workspaces with a **15-second timeout**, **512 KB source limit**, and **100 KB stdout cap**.
- **Real-Time Groq SSE Streaming**: Streams token-by-token responses for **Analyze**, **Fix**, **Explain**, **Optimize**, and **AI Write (Generate Code)** without blocking the UI.
- **Ergonomic IDE Controls**: Includes Monaco Editor (`@monaco-editor/react`), dark/light themes, font size controls, bracket matching, minimap, exit code & execution timer telemetry, and `Ctrl + Enter` instant run.
- **Unified Single-Origin Deployment**: Multi-stage `Dockerfile` builds the Vite `dist/` bundle and serves it directly from FastAPI alongside `/api/execute/*` and `/health`.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Frontend** | React 19, TypeScript 5.5, Vite 6, Tailwind CSS 4, `@monaco-editor/react` 4.6, `lucide-react` |
| **Backend** | Python 3.11, FastAPI 0.111, Uvicorn 0.30, Pydantic 2.7, `httpx` 0.27 |
| **Compilers & Runtimes** | Python, Node.js, `gcc`, `g++`, `javac` / `java` (OpenJDK) |
| **AI Inference** | Groq OpenAI-Compatible Chat Completions API (`llama-3.3-70b-versatile`) via SSE |
| **Containerization** | Multi-stage `Dockerfile` & `render.yaml` |

---

## Impact

- **Predictable Resource Guardrails**: Hard-bounded `15s` execution timeouts, `512 KB` source caps, and `100 KB` output limits prevent infinite loops from stalling the execution container.
- **Zero Database Overhead**: Stateless execution and AI proxying eliminate database provisioning and migration complexity.
- **Token-by-Token SSE Feedback**: Direct `httpx` Server-Sent Events streaming minimizes perceived latency for AI code explanations and fixes.

---

## Author & Links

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

## License

Governed by the [Proprietary License](LICENSE.md) (*Copyright © 2024–2026 Tharunkumar K — All Rights Reserved*). Upstream collaborator repository: [Sanjay105688/DevPilot](https://github.com/Sanjay105688/DevPilot).

<!-- =========================================================================
   SEO & RECRUITER METADATA
   Project: Dev-Pilot — Browser Code Playground with Monaco Editor & Groq AI
   Tech: React 19, TypeScript, Vite, Tailwind CSS, FastAPI, Uvicorn, Groq LLaMA 3
   Author/Collaborator: Tharunkumar K (Tharun4743) & Sanjay S
========================================================================= -->
