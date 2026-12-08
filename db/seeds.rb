# ==============================================================================
# Seeds for buihoangthai.com
#
# Idempotent: safe to run again on production (`bin/rails db:seed`).
# Records are matched by slug / name and updated in place. Child records that
# the seeds own (project metrics, achievements, links, tags) are replaced, so
# edits made to those in /admin will be overwritten on the next seed run.
# Content source: CV_Bui_Hoang_Thai (AI / Backend / Go / Rails / DevOps, Dec 2026).
# ==============================================================================

# ==============================================================================
# PROFILE
# ==============================================================================
profile = Profile.first_or_initialize
profile.update!(
  full_name: "Bùi Hoàng Thái",
  headline: "AI engineer, multi-agent systems & backend",
  intro: "I turn messy business data into AI systems that do the work.",
  location: "Hanoi, Vietnam",
  email: "hoangthai.ftu53@gmail.com",
  availability_text: "Open to AI engineer and backend roles",
  cv_url: "/cv.pdf",
  bio: <<~BIO.strip
    I’m a software engineer at Amcolab in Hanoi with three years of production experience in Ruby on Rails, Go and Python. I’ve shipped eight client and internal products, from restaurant ERP and live streaming to marketplaces, mobility and AI platforms, and I increasingly own the AI layer on top of them.

    My favourite problems start with messy, scattered data. I collect and structure it, build agents that read and reason over it, then close the loop so the system learns from its own outcomes. Right now I’m the sole engineer on Mira, an autonomous AI pre-sales platform, and I co-design Dexxa Delivery, Amcolab’s agent-factory offering.

    I studied Foreign Economics at Foreign Trade University before moving into software, and that background still shapes how I think about sales, payments and B2B workflows. I mentor junior developers and work fully in English.
  BIO
)

# ==============================================================================
# SOCIAL LINKS
# ==============================================================================
{
  "GitHub" => "https://github.com/thaibhoang",
  "LinkedIn" => "https://www.linkedin.com/in/thai-bui-hoang",
  "Email" => "mailto:hoangthai.ftu53@gmail.com"
}.each_with_index do |(platform, url), index|
  link = SocialLink.find_or_initialize_by(profile: profile, platform: platform)
  link.update!(url: url, position: index + 1)
end

# ==============================================================================
# EXPERIENCE
# ==============================================================================
experience = Experience.find_or_initialize_by(profile: profile, company: "Amcolab Co., Ltd", role: "Software Engineer")
experience.update!(
  start_on: Date.new(2024, 1, 1),
  end_on: nil,
  position: 1,
  description: <<~DESC.strip
    Joined on Rails backend work and grew into leading delivery of AI systems. I design, build and operate products end to end, from schema and API design to deployment and production fixes, across ERP, real-time media, marketplaces, mobility and AI platforms.

    I co-design Dexxa Delivery, Amcolab’s agent-factory offering: a deployment playbook covering model routing, caching, long-running tasks, context-bloat control and the split between product and tech specs. I present it in client demos.

    I mentor junior developers through onboarding, task breakdown, code-review standards and pair debugging, and introduced AI-agent pull-request review into the team’s workflow.
  DESC
)
profile.experiences.where.not(id: experience.id).destroy_all

# ==============================================================================
# SKILLS
# ==============================================================================
skill_groups = {
  "Agentic AI" => [ "Multi-agent orchestration", "AI Factory pipelines", "Tool calling", "MCP servers & clients", "Context engineering", "Model routing & failover", "Human-in-the-loop review", "RAG" ],
  "LLMs & platforms" => [ "Claude & Claude Code", "Anthropic API", "Gemini", "OpenAI / Codex", "DeepSeek", "Dify", "OpenClaw", "Playwright" ],
  "Backend" => [ "Python", "Ruby on Rails", "Go", "Node.js / Express", "PostgreSQL & PostGIS", "SQLite", "Redis", "Sidekiq / Solid Queue", "WebSockets & SSE" ],
  "Cloud & DevOps" => [ "AWS (EC2, S3, CloudFront)", "Terraform", "Docker", "nginx", "Cloudflare", "GitHub Actions", "Linux VPS (Hetzner)" ],
  "Frontend" => [ "React.js", "Hotwire", "TailwindCSS", "TypeScript" ]
}
profile.skills.destroy_all
skill_groups.each_with_index do |(group, names), group_index|
  names.each_with_index do |name, index|
    profile.skills.create!(group_name: group, name: name, position: (group_index * 20) + index + 1)
  end
end

# ==============================================================================
# CATEGORIES & TAGS
# ==============================================================================
category = ->(slug, name) { Category.find_or_create_by!(slug: slug) { |c| c.name = name } }
cat_backend = category.call("backend", "Backend")
cat_ai      = category.call("ai", "AI")
cat_system  = category.call("system-design", "System Design")
category.call("rails", "Rails")
category.call("devops", "DevOps")

tag_names = {
  "rails" => "Rails", "react" => "React", "redis" => "Redis", "websockets" => "WebSockets",
  "postgresql" => "PostgreSQL", "sidekiq" => "Sidekiq", "ai" => "AI", "hotwire" => "Hotwire",
  "architecture" => "Architecture", "docker" => "Docker", "go" => "Go", "postgis" => "PostGIS",
  "python" => "Python", "sqlite" => "SQLite", "claude" => "Claude", "mcp" => "MCP",
  "llm-agents" => "LLM agents", "aws" => "AWS", "github-actions" => "GitHub Actions",
  "terraform" => "Terraform", "cloudflare" => "Cloudflare", "playwright" => "Playwright",
  "nodejs" => "Node.js", "cpp" => "C++", "dify" => "Dify", "stripe" => "Stripe",
  "security" => "Security"
}.freeze
tag = ->(slug) { Tag.find_or_create_by!(slug: slug) { |t| t.name = tag_names.fetch(slug) } }

# ==============================================================================
# PROJECTS
# ==============================================================================
upsert_project = lambda do |slug, attrs, tags:, metrics: [], achievements: [], links: []|
  project = Project.find_or_initialize_by(slug: slug)
  project.update!({ status: :published, published_at: attrs[:started_on]&.to_time || Time.current }.merge(attrs))

  project.project_metrics.destroy_all
  metrics.each_with_index do |(name, legacy, improved), index|
    project.project_metrics.create!(name: name, legacy_value: legacy, improved_value: improved, position: index + 1)
  end

  project.project_achievements.destroy_all
  achievements.each_with_index do |(title, description), index|
    project.project_achievements.create!(title: title, description: description, position: index + 1)
  end

  project.project_links.destroy_all
  links.each_with_index do |(kind, label, url), index|
    project.project_links.create!(kind: kind, label: label, url: url, position: index + 1)
  end

  # Drop the random placeholder images the first version of the seeds used.
  project.project_visuals.where("image_url LIKE ?", "%picsum.photos%").destroy_all

  project.project_tags.destroy_all
  tags.each { |slug_name| project.project_tags.create!(tag: tag.call(slug_name)) }
  project
end

upsert_project.call(
  "mira",
  {
    title: "Mira — AI sales & marketing intelligence platform",
    client_kind: "Internal product, Amcolab",
    role: "Sole engineer",
    started_on: Date.new(2026, 10, 1),
    ended_on: nil,
    position: 1,
    featured: true,
    summary: "An autonomous pre-sales agent that finds, qualifies and prioritises B2B prospects in Japan, the US and Europe with source-cited evidence, then drafts personalised outreach for a salesperson to approve. I built it end to end, alone: 540+ pull requests in six weeks, backed by 3,000+ automated tests.",
    challenge: <<~TEXT.strip,
      Lead signals were scattered across websites, spreadsheets, screenshots and an internal knowledge base. Salespeople spent their time collecting and cleaning data instead of selling, and nothing learned from which messages actually got sent.

      An agent that touches prospects and customer data also has to be safe by default. It can’t run shell commands, write files or call arbitrary services, and every action has to be auditable.
    TEXT
    solution: <<~TEXT.strip,
      I built an append-only SQLite data layer (100+ modules, 135 versioned migrations, an audit trail, PII redaction and daily off-site backups to AWS S3) that turns scattered signals into a clean, structured lead store.

      On top of it sits a multi-LLM engine with automatic failover from Claude Code to Gemini to ChatGPT/Codex, behind a deny-by-default tool gate that blocks shell access, file writes and unapproved web or MCP calls and meters every lookup. The agent drafts emails, contact-form messages and LinkedIn notes; a salesperson approves each one before it goes out.

      Mira is also exposed as a remote MCP server with OAuth, so each salesperson’s Claude can act only on the leads they own. A Python Sales Console adds role-based permissions, an AI sales coach and auto-generated daily plans, and a weekly job mines the draft-to-send funnel to propose prompt improvements.
    TEXT
    meta_description: "Mira: an autonomous AI pre-sales platform with multi-LLM failover, a deny-by-default tool gate and a remote MCP server, built by one engineer in six weeks."
  },
  tags: %w[python sqlite claude mcp llm-agents aws github-actions],
  metrics: [
    [ "Pull requests in the first six weeks", nil, "540+" ],
    [ "Automated tests gating every merge", nil, "3,000+" ],
    [ "Versioned database migrations", nil, "135" ],
    [ "LLM providers behind automatic failover", nil, "3" ]
  ],
  achievements: [
    [ "Source-cited prospecting", "Discovers and ranks B2B prospects across Japan, the US and Europe, attaching the evidence behind every claim so a salesperson can check it quickly." ],
    [ "Deny-by-default tool gate", "Shell access, file writes and unapproved web or MCP calls are blocked; every lookup is metered and logged." ],
    [ "Learns from outcomes", "A weekly run compares what was drafted with what was actually sent and proposes prompt changes." ],
    [ "Remote MCP server with OAuth", "Each salesperson’s Claude works only on the leads they own." ],
    [ "Marketplace job scanning", "Scans 8 freelance marketplaces and rates each job’s fit with AI, on scheduled GitHub Actions runs." ]
  ]
)

upsert_project.call(
  "dexxa",
  {
    title: "Dexxa — AI code review & acceptance-testing agents",
    client_kind: "Internal tool, Amcolab",
    role: "Designer & builder",
    started_on: Date.new(2026, 4, 1),
    ended_on: nil,
    position: 3,
    featured: true,
    summary: "Two AI agents in the team’s GitHub workflow: one reviews every pull request against the feature spec, the other turns Notion acceptance criteria into Playwright end-to-end tests. They run around the clock on a dedicated machine, triggered by GitHub webhooks.",
    challenge: <<~TEXT.strip,
      Code review was a bottleneck, and acceptance criteria lived in Notion, disconnected from the code that was supposed to satisfy them. Reviewers read specs and diffs side by side, and end-to-end tests were written by hand, late, if at all.

      Any automation also had to be safe to give repository access to: no push rights and no open inbound ports.
    TEXT
    solution: <<~TEXT.strip,
      I designed a two-agent system, pr-reviewer and ac-tester, on OpenClaw with DeepSeek models. GitHub webhooks reach a small Express.js service through Cloudflare Tunnel, so the host opens no inbound ports.

      Through GitHub MCP and Notion MCP the agents read the pull-request diff together with the feature spec and acceptance criteria, post review comments directly on the pull request, and generate Playwright scenarios from the criteria. They act through a least-privilege GitHub App. Getting branch protection right meant separating Contents write from Pull requests write, so the bot can review without being able to push.
    TEXT
    meta_description: "Dexxa: two AI agents that review pull requests against Notion specs and generate Playwright tests, wired into GitHub through MCP and Cloudflare Tunnel."
  },
  tags: %w[llm-agents mcp playwright nodejs cloudflare],
  achievements: [
    [ "Spec-aware reviews", "Comments reference the feature’s acceptance criteria, not just the diff." ],
    [ "Tests from acceptance criteria", "Playwright E2E scenarios generated straight from Notion." ],
    [ "No inbound ports", "Webhooks arrive over Cloudflare Tunnel; the agents run 24/7 on a dedicated machine." ],
    [ "Least-privilege GitHub App", "The bot can comment and review, but cannot push." ]
  ]
)

upsert_project.call(
  "navagit",
  {
    title: "Navagit — AI-powered travel booking platform",
    client_kind: "B2B client project",
    role: "AI Factory & integration engineer",
    started_on: Date.new(2026, 8, 1),
    ended_on: Date.new(2026, 10, 31),
    position: 2,
    featured: true,
    summary: "A platform that unifies Travelport and Sabre (flights, hotels and transfers) behind one API for travel agencies, with AI assistants in their daily work. I built the client an AI Factory and used it to deliver the Travelport integration in C++.",
    challenge: "Travelport and Sabre model search, pricing and booking very differently, and the Travelport side had to be written in C++ against a large, unforgiving API. The client wanted it delivered quickly without giving up review and test discipline.",
    solution: <<~TEXT.strip,
      I built an agentic development pipeline, an AI Factory with Claude as the primary model, where agents plan, generate, review and test integration code in stages, with a person checking each hand-off.

      The factory delivered the Travelport integration in C++, mapping search, pricing and booking into one unified API alongside Sabre. I also embedded AI assistants into the agencies’ daily operations.
    TEXT
    meta_description: "Navagit: an AI Factory pipeline with Claude that delivered a C++ Travelport integration behind a unified travel booking API."
  },
  tags: %w[claude llm-agents cpp],
  achievements: [
    [ "AI Factory pipeline", "Agents plan, generate, review and test code in stages, with Claude as the primary model and human checkpoints between them." ],
    [ "Travelport in C++", "Search, pricing and booking mapped into one unified API alongside Sabre." ]
  ]
)

upsert_project.call(
  "sportymatchy",
  {
    title: "SportyMatchy — Find a badminton or pickleball game nearby",
    client_kind: "Product",
    role: "Full-stack & infrastructure",
    started_on: Date.new(2025, 12, 1),
    ended_on: Date.new(2026, 3, 31),
    position: 4,
    featured: true,
    summary: "A Rails 8 marketplace where badminton and pickleball players find games and teammates on a map, matched by skill range. Listings come from players and from an LLM pipeline that reads Vietnamese social posts; a Go microservice handles chat.",
    challenge: <<~TEXT.strip,
      Players organise games in Facebook groups with free-form Vietnamese posts: no structure, slang for skill levels, relative times like “tonight”, and short addresses that geocoders struggle with.

      Turning that into searchable, map-based listings with real-time chat had to fit a small budget and a single VPS.
    TEXT
    solution: <<~TEXT.strip,
      Rails 8 with Hotwire owns the domain: skill-range matchmaking, PostGIS radius search on clustered Google Maps, and a cache-first geocoding table that keeps API costs predictable. A Go scraper feeds raw posts to an LLM constrained to a strict JSON schema and validates every result before an HMAC-signed ingest into Rails.

      Chat runs in a separate Go WebSocket microservice built on the Hub pattern. Rack::Attack and Rails 8 authentication rate limits handle abuse. It all ships with Docker and nginx on Hetzner behind Cloudflare, including a fix for an internal Docker hostname that leaked into browser WebSocket URLs.
    TEXT
    meta_description: "SportyMatchy: Rails 8 + PostGIS sports matchmaking with an LLM extraction pipeline and a Go WebSocket chat service."
  },
  tags: %w[rails go postgis postgresql hotwire redis docker cloudflare],
  metrics: [
    [ "Listing ingestion", "Manual only", "Players + LLM pipeline" ],
    [ "Geocoding API calls", "One per listing", ">80% cache hits" ]
  ],
  achievements: [
    [ "LLM extraction pipeline", "Raw Vietnamese posts become validated JSON, with skill-level mapping and timezone-aware time resolution." ],
    [ "Map-first discovery", "PostGIS radius search over clustered Google Maps markers." ],
    [ "Go chat microservice", "A Hub-pattern WebSocket service broadcasting alongside the Rails monolith." ],
    [ "Abuse controls", "Rack::Attack IP throttles plus Rails 8 authentication rate limits." ],
    [ "Single-VPS deployment", "Docker, nginx and Cloudflare on Hetzner, with DNS through Cloudflare Registrar." ]
  ],
  links: [
    [ "live", "Visit sportymatchy.com", "https://sportymatchy.com" ],
    [ "github", "Source on GitHub", "https://github.com/thaibhoang/giao-luu" ]
  ]
)

upsert_project.call(
  "aiorder",
  {
    title: "Aiorder — Smart restaurant management system",
    client_kind: "Client project",
    role: "Backend engineer",
    started_on: Date.new(2025, 4, 1),
    ended_on: Date.new(2025, 11, 30),
    position: 5,
    featured: false,
    summary: "An O2O ERP for restaurants covering reservations, orders, shifts and inventory with real-time sync across departments, Stripe and Square payments, and a Dify-powered ordering assistant grounded in each guest’s history.",
    challenge: <<~TEXT.strip,
      Restaurants needed one platform connecting front-of-house (reservations, orders, payments) with back-of-house (kitchen, inventory, shifts) in real time, plus menu suggestions based on each guest’s history.

      Payments had to survive POS offline mode and late webhooks, and the system served Japanese restaurants, so every timestamp had to be right in JST.
    TEXT
    solution: <<~TEXT.strip,
      A modular Rails backend with WebSocket order sync across kitchen, service and management screens, Stripe and Square POS integrations that reconcile offline-mode payments and out-of-order webhooks, and Dify for a personalised ordering assistant.

      I built a Go gateway that streams Dify responses over Server-Sent Events, with auth middleware, TTL caching and graceful shutdown, and provisioned the AWS stack (EC2, S3, CloudFront) with Terraform.
    TEXT
  },
  tags: %w[rails react go ai dify postgresql websockets stripe aws terraform],
  metrics: [
    [ "Order sync", "Manual refresh", "Real time" ],
    [ "Per-image overhead on list endpoints", "~140 ms", "Removed" ],
    [ "Reservation times in JST", "~9 h off", "Correct" ]
  ],
  achievements: [
    [ "AI ordering assistant", "Dify grounded in each guest’s order history and live restaurant data." ],
    [ "Go SSE gateway", "Streams LLM responses with auth middleware, TTL caching and graceful shutdown." ],
    [ "Payments that reconcile", "Stripe and Square POS, including offline mode and webhook timing." ],
    [ "Infrastructure as code", "EC2, S3 and CloudFront provisioned with Terraform." ],
    [ "Production fixes", "Explicit timestamptz casting fixed a 9-hour offset; skipping per-record uploader setup removed ~140 ms per image." ]
  ]
)

upsert_project.call(
  "aituber",
  {
    title: "Aituber — AI virtual idol interaction platform",
    client_kind: "Client project",
    role: "Backend engineer",
    started_on: Date.new(2024, 8, 1),
    ended_on: Date.new(2025, 3, 31),
    position: 6,
    featured: false,
    summary: "Real-time chat, karaoke and YouTube live streaming for an AI virtual idol, built to keep thousands of concurrent fans in sync.",
    challenge: "The platform had to sustain high-concurrency WebSocket connections for chat, reactions and karaoke events while processing and syncing audio and video for YouTube Live, all with low latency.",
    solution: <<~TEXT.strip,
      A segmented ActionCable architecture backed by Redis pub/sub for fan-out, FFmpeg with a Node.js sidecar for real-time audio and video sync, and Sidekiq jobs tuned so streaming stays stable under load.

      Media is stored on S3 and delivered through CloudFront from EC2.
    TEXT
  },
  tags: %w[rails redis websockets sidekiq postgresql aws],
  metrics: [
    [ "Concurrent WebSocket connections", "~200", "2,000+" ],
    [ "Message delivery latency", "> 500 ms", "< 80 ms" ]
  ],
  achievements: [
    [ "Real-time scale", "Sustained 2,000+ concurrent WebSocket connections per instance without dropped messages." ],
    [ "YouTube Live integration", "Stable live streaming with synchronised audio and video via FFmpeg and Node.js." ],
    [ "Karaoke sync", "Lyric events broadcast over ActionCable with tight drift tolerance." ]
  ]
)

upsert_project.call(
  "ainory",
  {
    title: "AINORY — Social taxi carpool matching",
    client_kind: "Client project",
    role: "Backend engineer",
    started_on: Date.new(2024, 4, 1),
    ended_on: Date.new(2024, 7, 31),
    position: 7,
    featured: false,
    summary: "A carpool platform where drivers post trip offers and riders join in real time, with a Rails matching engine built for transactional integrity at peak hours.",
    challenge: "Matching several riders racing for the same seat without race conditions, while delivering instant status updates and keeping spatial queries fast.",
    solution: "Match processing is serialised per trip with PostgreSQL advisory locks, so unrelated trips never block each other. ActionCable broadcasts confirmations to everyone on the trip, and PostGIS keeps proximity search fast as data grows."
  },
  tags: %w[rails postgresql redis websockets],
  metrics: [
    [ "Matching conflicts", "Frequent races", "Zero" ],
    [ "Match confirmation", "> 1 s", "< 200 ms" ]
  ],
  achievements: [
    [ "Zero match conflicts", "PostgreSQL advisory locks eliminated concurrent matching races." ],
    [ "Real-time confirmations", "Match and rejection notifications over ActionCable, without polling." ]
  ]
)

upsert_project.call(
  "listtool",
  {
    title: "Listtool — Automated lead generation",
    client_kind: "Client project",
    role: "Backend engineer",
    started_on: Date.new(2024, 1, 1),
    ended_on: Date.new(2024, 3, 31),
    position: 8,
    featured: false,
    summary: "A scraping engine that extracts contact data from very different websites, maps outreach templates onto their contact forms and sends follow-up email in the background.",
    challenge: "Every target site uses a different form structure and field naming, so a one-size-fits-all submission strategy was impossible.",
    solution: "A field-matching engine analyses each form and maps templates onto it. Selenium handles scraping, and Sidekiq runs form submission and email delivery asynchronously with validation along the way."
  },
  tags: %w[rails postgresql sidekiq],
  achievements: [
    [ "Adaptive form mapper", "Maps one template onto many different form structures." ],
    [ "Background delivery", "Sidekiq workers with validation for reliable email and form submission." ]
  ]
)

upsert_project.call(
  "research-desk",
  {
    title: "Research desk — Scheduled multi-agent analysts",
    client_kind: "Side project",
    role: "Builder",
    started_on: nil,
    ended_on: nil,
    position: 9,
    featured: false,
    published_at: Time.zone.local(2026, 12, 1),
    summary: "Scheduled agents that research stocks and scan job markets in Australia, Singapore, Japan and Vietnam, report what they find and debate each other’s conclusions before a report goes out. Originally built on Grok, now migrated to Claude.",
    solution: "Each agent has its own prompt, memory and data, runs on a schedule, and posts findings that other agents can challenge. Moving from Grok to Claude meant porting prompts, memory and scheduled runs without losing the agents’ history."
  },
  tags: %w[claude llm-agents],
  achievements: [
    [ "Agents that argue", "Findings are challenged by another agent before they reach a report." ],
    [ "Scheduled runs", "Research and job-market scans run on their own, on a timetable." ]
  ]
)

# ==============================================================================
# BLOG POSTS
# ==============================================================================
upsert_post = lambda do |slug, attrs, tags:|
  post = Post.find_or_initialize_by(slug: slug)
  post.update!({ status: :published }.merge(attrs))
  post.post_tags.destroy_all
  tags.each { |slug_name| post.post_tags.create!(tag: tag.call(slug_name)) }
  post
end

upsert_post.call(
  "540-pull-requests-in-six-weeks-as-a-team-of-one",
  {
    title: "540 pull requests in six weeks as a team of one",
    excerpt: "How I build Mira alone without losing control of it: small pull requests, tests as the contract, append-only data, and AI agents that write code I still review.",
    published_at: Time.zone.local(2026, 12, 5, 9),
    featured: true,
    category: cat_ai,
    content: <<~CONTENT
      Mira is an AI pre-sales platform: it finds and qualifies B2B prospects, drafts outreach, and waits for a salesperson to approve it. I’m the only engineer on it. In the first six weeks that meant a little over 540 merged pull requests and a test suite that grew past 3,000 cases.

      That pace is not about typing fast. It comes from a handful of rules that let one person move quickly without the codebase turning into something only they can understand, and only for a while.

      ## Small pull requests are the unit of work

      Every change is a pull request, even when I’m the only reviewer. A pull request forces me to write down what changed and why, and it gives CI one clear thing to judge. Most of mine touch a single concern: one migration, one tool, one prompt change. When something breaks, the history points straight at the change that did it.

      ## Tests are the contract

      With no teammate to catch mistakes, the test suite is the teammate. Every merge is gated by GitHub Actions, and a red build blocks the merge. I write tests for behaviour that matters to a salesperson (a lead is never contacted twice, a draft never leaves without approval, personal data is redacted in logs) before I write tests for internals.

      The suite is what makes the rest of this post possible. AI-assisted refactors are safe to accept because the tests say so, not because the diff looks plausible.

      ## Append-only data, versioned migrations

      Mira’s data layer is append-only SQLite with an audit trail. Nothing is updated in place that I might later need to explain. Schema changes are versioned migrations, 135 of them so far, and each one is small enough to review in a minute. Daily off-site backups to S3 mean a bad migration costs an afternoon, not the data.

      ## AI writes, I own

      I use Claude Code heavily. Agents draft code, tests and migrations; I decide what gets merged. The rule I hold myself to is simple: I don’t merge a diff I couldn’t explain to someone else. When an agent produces something I don’t understand, that is a signal to slow down, not to trust it more.

      The other half of this is giving agents good context: a clear task, the relevant files, the conventions of the codebase. Most bad AI-generated code I’ve seen came from a vague request, not a weak model.

      ## Ship on a schedule

      Deploys run on a schedule from a self-hosted runner, behind nginx. I don’t decide each day whether to ship; the pipeline does, based on what passed. That removes a surprising amount of friction, and it means production is never more than a few hours behind main.

      ## What I’d tell another solo engineer

      - Treat yourself as a team: pull requests, reviews, CI, even if every name on them is yours.
      - Spend your first week on the test harness and the deploy pipeline. Everything after gets faster.
      - Keep data append-only until you have a strong reason not to.
      - Use AI to go faster, and tests to stay honest about what it produced.
    CONTENT
  },
  tags: %w[claude llm-agents python github-actions]
)

upsert_post.call(
  "deny-by-default-a-tool-gate-for-llm-agents",
  {
    title: "Deny by default: the tool gate in front of my sales agent",
    excerpt: "An agent that reads the open web and touches customer data needs limits that live outside the model. Here is how Mira decides what its agents are allowed to do.",
    published_at: Time.zone.local(2026, 11, 20, 9),
    featured: true,
    category: cat_ai,
    content: <<~CONTENT
      Mira’s agents read company websites, spreadsheets and an internal knowledge base, then write messages to real people. That combination is exactly where things go wrong: a scraped page can contain instructions, a model can misread a task, and a single bad tool call can leak data or contact the wrong person.

      So the agents don’t decide what they’re allowed to do. A gate outside the model does.

      ## Start from nothing

      The gate begins with an empty allowlist. Shell access is blocked. File writes are blocked. Outbound web requests and MCP calls are blocked unless the specific tool is approved for that task. Adding a capability is a code change with a test, not a line in a prompt.

      A simplified version of the idea:

      ```python
      ALLOWED = {"search_company", "fetch_page", "read_lead", "save_draft"}

      def call_tool(name, args, *, run):
          if name not in ALLOWED:
              run.audit("blocked", name, args)
              raise ToolDenied(name)
          run.meter(name)
          return TOOLS[name](**args)
      ```

      The real gate is more involved, but the shape is the same: the model can ask for anything, and only approved calls ever execute.

      ## Meter every lookup

      Every allowed call is counted and logged against the run that made it. That gives me three things at once: a cost picture per lead, a hard ceiling that stops a confused agent from looping, and an audit trail I can read when a salesperson asks why the agent said something.

      ## Failover without losing the rules

      Mira can run on Claude Code, Gemini or ChatGPT/Codex and fails over automatically when a provider has trouble. Because the gate sits outside the model, switching providers changes nothing about what the agent may do. I don’t have to trust that three different models interpret the same safety prompt the same way.

      ## People stay in the loop

      The last gate is a person. Agents draft emails, contact-form messages and LinkedIn notes; nothing is sent until a salesperson approves it. Those approvals are also data: a weekly job compares what was drafted with what was actually sent and turns the gap into prompt-improvement proposals that I review.

      ## Scope by owner

      Mira is also available as a remote MCP server with OAuth. Each salesperson connects their own Claude, and the server only exposes the leads that person owns. The model never sees the rest, so it can’t leak it.

      ## The takeaway

      Prompts describe what you want an agent to do. Limits on what it can do belong in code, outside the model, where they can be tested and don’t change when you switch providers.
    CONTENT
  },
  tags: %w[llm-agents mcp security python]
)

upsert_post.call(
  "two-agents-one-pull-request-ai-review-with-mcp",
  {
    title: "Two agents, one pull request: AI code review wired into GitHub with MCP",
    excerpt: "How Dexxa’s pr-reviewer and ac-tester agents read a diff alongside its Notion spec, comment on the pull request, and why the GitHub App permissions took longer than the agents.",
    published_at: Time.zone.local(2026, 7, 15, 9),
    category: cat_ai,
    content: <<~CONTENT
      Dexxa is our internal pair of review agents at Amcolab. One, pr-reviewer, reads every pull request. The other, ac-tester, turns acceptance criteria into end-to-end tests. They run on OpenClaw with DeepSeek models on a dedicated machine that stays on around the clock.

      ## Getting events in without opening ports

      GitHub sends webhooks for pull-request events. Instead of exposing the machine, a small Express.js service receives them through Cloudflare Tunnel. Nothing listens on a public port, and the tunnel can be revoked in one place.

      ## Context is the whole game

      A reviewer that only sees the diff can comment on style and obvious bugs. A useful reviewer knows what the change was supposed to do. Through Notion MCP, pr-reviewer pulls the feature spec and acceptance criteria for the ticket; through GitHub MCP it reads the diff and posts review comments directly on the pull request.

      The difference shows in the comments. “This function is long” becomes “the spec says archived projects must stay visible to admins, and this query filters them out for everyone.”

      ## Tests from acceptance criteria

      ac-tester reads the same criteria and generates Playwright scenarios for them. This is the younger half of the system and still needs a human pass, but starting from generated scenarios is much faster than starting from a blank file, and it keeps the tests tied to the spec rather than to the implementation.

      ## The part that took longest: permissions

      The agents act through their own GitHub App with the least privilege that works. That sounds simple until branch protection gets involved. Being able to comment, review and see checks is a different permission from being able to push. I wanted the bot to have Pull requests write and not Contents write, so it can review but can never change code. Untangling which action needed which permission took more debugging than the prompts did.

      ## What I’d keep

      - Feed the agent the spec, not just the diff.
      - Keep the bot unable to push. Review is a read-and-comment job.
      - Put webhooks behind a tunnel instead of an open port.
      - Treat generated tests as a draft that a person signs off.
    CONTENT
  },
  tags: %w[llm-agents mcp playwright cloudflare]
)

upsert_post.call(
  "two-production-bugs-from-a-restaurant-erp",
  {
    title: "Two production bugs from a restaurant ERP: a 9-hour clock and a 140 ms image",
    excerpt: "Reservations that drifted by nine hours in Japan and list pages that slowed down with every photo: what caused each one in Aiorder and how small the fixes turned out to be.",
    published_at: Time.zone.local(2026, 5, 20, 9),
    category: cat_backend,
    content: <<~CONTENT
      Aiorder is a restaurant ERP I worked on for Japanese clients: reservations, orders, shifts, inventory and payments. Two bugs from that project stuck with me because the symptoms were loud and the fixes were tiny.

      ## Reservations nine hours off

      Some reservation times showed up nine hours away from what the guest had booked. Nine hours is exactly the gap between Japan Standard Time and UTC, which is the first clue: somewhere a local time was being read as UTC, or the other way round.

      The cause was a mix of columns and queries that didn’t agree on what a timestamp meant. Some values were stored without a timezone, the database session ran in one zone, the application in another, and a few raw SQL queries compared them directly.

      The fix had two parts. Queries that compared times cast explicitly to timestamptz, so PostgreSQL knew which zone each value belonged to. And the session timezone was configured consistently, so nothing depended on a server default.

      ```sql
      WHERE reserved_at::timestamptz >= $1::timestamptz
      ```

      The lesson I took away: decide once where time is stored in UTC and where it is shown in local time, and make every boundary between the two explicit.

      ## A list page that got slower with every photo

      Menu list endpoints were slow in a way that scaled with the number of items. Profiling showed roughly 140 ms per image, spent before any image was even served.

      Images were handled by CarrierWave with fog-aws. Generating a URL instantiated an uploader per record, and that setup was opening a TCP and TLS connection to S3 each time, just to build a string the app could have built itself.

      The fix was to stop instantiating uploaders on list endpoints and build the URLs directly from the stored path and the CDN host. The per-image overhead disappeared, and the code got simpler.

      ## What both bugs have in common

      Neither was hard once found. Both hid behind defaults: a server timezone nobody chose and a library convenience that did network work behind a method that looked free. When a production bug scales with something (hours, items, users), look for the default that scales with it.
    CONTENT
  },
  tags: %w[rails postgresql aws]
)

# --- Earlier posts (dates fixed so re-seeding doesn't move them) ---

upsert_post.call(
  "building-high-concurrency-messaging-with-actioncable-and-redis",
  {
    title: "Building High-Concurrency Messaging with ActionCable and Redis",
    excerpt: "Real-world lessons from engineering a low-latency messaging engine that handles thousands of concurrent " \
             "users — using ActionCable, Redis pub/sub, and careful connection management.",
    published_at: Time.zone.local(2026, 4, 25, 9),
    featured: false,
    category: cat_backend,
    content: <<~CONTENT
      When we set out to build Aituber's real-time interaction platform, the primary challenge was clear: thousands of users simultaneously chatting, sending reactions, and watching a live stream — all requiring sub-100ms message delivery.

      Why ActionCable and Redis

      Rails' ActionCable provides an abstraction over WebSockets that integrates naturally into the Rails ecosystem. Backed by Redis as the pub/sub adapter, it scales horizontally across multiple Puma processes and dyno instances.

      Key Architecture Decisions

      The first decision was channel segmentation. Instead of one monolithic channel, we split communication into purpose-specific channels: ChatChannel for user messages and reactions, StreamStatusChannel for live/offline state broadcasts, and KaraokeChannel for synchronized lyrics events. This reduced noise and allowed independent scaling of each concern.

      The second decision was Redis pipeline batching. High-frequency events such as reactions and viewer counts were batched using Redis pipelines before broadcasting, cutting round-trip overhead by roughly 60% during peak load.

      The third decision was connection lifecycle management. We implemented explicit subscribed and unsubscribed hooks to clean up Redis keys and prevent memory leaks in long-running sessions.

      Results

      Sustained 2,000+ concurrent WebSocket connections per instance. Average message delivery latency under 80ms under normal load. Zero dropped messages during YouTube Live integration tests.
    CONTENT
  },
  tags: %w[rails websockets redis]
)

upsert_post.call(
  "designing-a-trip-matching-engine-in-rails",
  {
    title: "Designing a Trip Matching Engine in Rails",
    excerpt: "How we architected the core matching logic for a social carpool platform — covering transactional integrity, " \
             "spatial queries, and real-time confirmations with ActionCable.",
    published_at: Time.zone.local(2026, 4, 18, 9),
    category: cat_system,
    content: <<~CONTENT
      AINORY was a social taxi carpool matching platform where drivers post trip offers and riders join them in real time. The matching engine was the heart of the system — and getting it wrong meant lost trips and angry users.

      The Problem Space

      A match event involves multiple concurrent actors: a driver broadcasting an available trip, multiple riders requesting to join simultaneously, and the system confirming one rider and notifying others. This is a classic optimistic concurrency problem.

      Solution: Serialized Matching with Advisory Locks

      We used PostgreSQL advisory locks to serialize matching per trip, ensuring only one join request is processed at a time without blocking unrelated trips. The lock is scoped to the trip ID, so parallel requests for different trips proceed independently.

      Real-Time Confirmations

      Once a match is confirmed, ActionCable broadcasts the result to all subscribers of that trip's channel. Riders see instant "Seat Taken" or "You're matched!" notifications without polling.

      Spatial Queries

      We used PostGIS extensions on PostgreSQL to query nearby trip offers within a configurable radius, avoiding full-table scans as the dataset grew.

      Outcome

      Matching conflicts reduced to zero after advisory lock implementation. Average match confirmation time under 200ms end-to-end. System handled peak-hour load without degradation.
    CONTENT
  },
  tags: %w[rails postgresql architecture]
)

upsert_post.call(
  "integrating-dify-ai-into-a-rails-backend",
  {
    title: "Integrating Dify AI into a Rails Backend for Personalized Ordering",
    excerpt: "A practical walkthrough of wiring a Dify RAG workflow into a Ruby on Rails backend — " \
             "covering API design, prompt context injection, and streaming responses to the frontend.",
    published_at: Time.zone.local(2026, 4, 10, 9),
    category: cat_ai,
    content: <<~CONTENT
      For Aiorder's personalized ordering assistant, we needed an AI layer that understood each user's order history and the current menu in real time. Dify's workflow engine was the right tool — but integrating it cleanly into Rails took some deliberate design.

      Dify as the AI Layer

      Dify provides a visual RAG workflow builder where you can define knowledge bases for menu items and user preferences, a retrieval strategy covering semantic search, keyword, and hybrid modes, and LLM prompt templates with dynamic variable injection. Our Rails backend's job was to be the orchestration layer between the user, our database, and Dify.

      Context Injection Pattern

      Each API call to Dify included a context payload built from the user's last 10 orders, the current table's active menu, and the time of day along with any active promotions. Keeping this payload lean was important — Dify's token window fills fast with large history arrays.

      Streaming Responses via SSE

      To give users a ChatGPT-like experience, we streamed Dify's response chunks back to the React frontend using Server-Sent Events, keeping the connection open until the full response was delivered.

      Lessons Learned

      Keep context payloads small. Cache menu data aggressively since it changes infrequently but is queried on every request. Monitor Dify workflow latency independently from Rails response time to isolate bottlenecks.
    CONTENT
  },
  tags: %w[rails ai react dify]
)

upsert_post.call(
  "building-an-llm-extraction-pipeline-for-vietnamese-sports-listings",
  {
    title: "Building an LLM Extraction Pipeline for Vietnamese Sports Listings",
    excerpt: "How I built a Go + LLM pipeline that reads raw Vietnamese Facebook posts about " \
             "badminton and pickleball meetups, extracts structured data, geocodes addresses in " \
             "Ho Chi Minh City, and feeds it into a Rails app — end to end in under 2 seconds per listing.",
    published_at: Time.zone.local(2026, 3, 28, 9),
    featured: false,
    category: cat_system,
    content: <<~CONTENT
      SportyMatchy is a map-based platform where badminton and pickleball players in Ho Chi Minh City can find teammates and join games. The manual posting flow was straightforward Rails. The hard part was the other data source — scraping raw text from Vietnamese Facebook groups and turning it into structured, geocoded listings automatically.

      A typical post looks like this: "Can 2 nam vang lai san 583 Nguyen Trai, 19h-21h toi nay, trinh trung binh yeu, phi 50k". No JSON. No standard format. Vietnamese slang, relative time references, and a short address that Google Maps may or may not resolve correctly.

      The Schema Contract

      Before writing a single line of Go or prompting the LLM, I defined a strict JSON Schema: listing_extraction.schema.json. This schema describes every field the LLM must produce — sport, title, start_at in ISO 8601 UTC, skill level range, slots needed, price estimate, location name, and contact info — with types, enums, and required constraints.

      The schema contract meant the LLM had one job: produce valid JSON matching this shape. Nothing else. No prose, no explanation. Just the object. This discipline paid off immediately: failures were binary. Either Go's JSON schema validator accepted the output, or it didn't. No ambiguous partial parses.

      Prompt Design: The Hard Parts

      Two things made prompt engineering genuinely difficult for this domain.

      The first was skill level taxonomy. Vietnamese players use a rich, informal spectrum to describe ability: yeu, trung binh yeu, trung binh, trung binh kha, kha, ban chuyen, chuyen nghiep — and several in-between variants. These are not synonyms; they represent distinct rungs on a ladder the local community understands intuitively. I had to enumerate all variants in the system prompt and map them to DB slugs explicitly. Early iterations without this caused the LLM to collapse the entire range into just "trung_binh".

      The second was relative time resolution. Posts say "toi nay" (tonight), "CN tuan sau" (next Sunday), or just "19h-21h". The LLM needs a reference date anchored to the Asia/Ho_Chi_Minh timezone to resolve these correctly before converting to UTC for storage. I inject the current local date and time into every user message so the model has a stable anchor. Without it, "toi nay" was being resolved to whatever the model's training data implied — completely wrong.

      Validation in Go

      The Go scraper uses a JSON schema validation library to check the LLM's response before doing anything else with it. If validation fails — hallucinated fields, wrong enum value, missing required key — the message goes to a dead-letter channel for logging and limited retry. Nothing partial ever reaches Rails.

      This boundary was one of the best architectural decisions in the whole project. It kept the Rails ingest endpoint clean — it could trust the payload shape completely.

      Geocoding: Cache-First with PostGIS

      Short Vietnamese addresses are notoriously ambiguous. "583 Nguyen Trai" could be in Quan 1 or Quan 5. Repeated geocoding API calls for the same address are wasteful and expensive.

      I built a geocoding_cache table in PostgreSQL keyed on the normalized location query string. Before calling Google Geocoding API, Rails checks this table. On a miss, it calls Google, stores the result as a geography point, and returns it. Cache hit rate in practice: over 80% after the first week, since many posts reference the same popular courts repeatedly.

      Idempotency via source_url

      Facebook post URLs are stable. Every scraped listing carries its source_url. A unique constraint on that column means re-running the scraper on the same post is a no-op — Rails returns the existing record. No duplicates accumulate even if the scraper processes the same group multiple times.

      The ingest endpoint itself is HMAC-signed using a shared secret between Go and Rails. No authentication token to manage, no OAuth dance — just a signed request header that Rails verifies before processing.

      Lessons From Building This

      Prompt iteration is the real cost. Infrastructure takes hours to set up. Getting the LLM to reliably output the right skill level slug for every Vietnamese variant took days of examples and edge-case testing. Budget more time here than you think.

      Vietnamese address geocoding has a ceiling. Some posts describe locations vaguely enough that even Google returns a district-level result, not a specific point. I accepted this: listings with a low-confidence coordinate get a nullable point and are hidden from the map feed until a background job retries with a better query.

      Go and Rails as a pipeline pair works well. Go handles the concurrency, HTTP fetching, and strict validation cleanly. Rails owns the domain model, geocoding cache, and serving. The HMAC boundary between them is thin and auditable. I would not reach for a message queue for a project at this scale — a direct signed POST is simpler and easier to debug.
    CONTENT
  },
  tags: %w[go rails postgresql architecture postgis]
)

puts "✅ Seed complete: #{Project.published.count} projects, #{Post.published.count} posts, #{profile.skills.count} skills"
