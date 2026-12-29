class_name CompetitionsData
extends RefCounted
## Fictional competition marketplace listings.
## Future Cities Innovation Challenge is fully playable in this prototype.

const LISTINGS := [
	{
		"id": "future_cities_2026",
		"name": "Future Cities Innovation Challenge",
		"category": "Innovation Challenge",
		"organiser": "CivicLab Urban Collective (Fictional)",
		"theme": "Smart Waste, Clean Streets & Practical Urban Systems",
		"eligibility": "Open to early-stage founders, students, and small teams (1–4 members). Solo or team entry allowed.",
		"deadline": "Round 1 Submissions Close in 14 Days",
		"format": "Written Application → Judging Shortlist → Live 5-Min Pitch & Panel Q&A",
		"requirements": [
			"Clear urban problem statement",
			"Digital waste-management solution outline",
			"Target stakeholder & adoption plan",
			"Pilot scope or evidence summary"
		],
		"status": "PLAYABLE",
		"status_color": "#55c98f",
		"shortlist_threshold": 50,
		"shortlist_weights": {
			"problem_understanding": 0.25,
			"innovation": 0.15,
			"feasibility": 0.25,
			"evidence_research": 0.25,
			"impact": 0.10
		},
		"weights": {
			"problem_understanding": 0.15,
			"innovation": 0.12,
			"feasibility": 0.18,
			"evidence_research": 0.18,
			"impact": 0.12,
			"presentation": 0.10,
			"response_quality": 0.15
		},
		"summary": "Develop an innovative, realistic solution to a real-world urban waste problem. Impress a three-judge panel across shortlisting and live Q&A to win a municipal pilot grant.",
		"reward_label": "Fictional Pilot Grant + City Lab Access"
	},
	{
		"id": "campus_spark_hack",
		"name": "Campus Spark 48-Hour Hackathon",
		"category": "Hackathon",
		"organiser": "Northbridge Tech Guild (Fictional)",
		"theme": "Rapid Civic & Accessibility Tools",
		"eligibility": "Teams of 2–4 builders with at least one working prototype.",
		"deadline": "Opens Next Month",
		"format": "48-Hour Build Sprint → 3-Min Live Demo",
		"requirements": [
			"Working clickable or coded demo",
			"Technical architecture snapshot",
			"Short pitch video"
		],
		"status": "PREVIEW",
		"status_color": "#eab365",
		"weights": {
			"innovation": 0.30,
			"feasibility": 0.25,
			"presentation": 0.25,
			"problem_understanding": 0.20
		},
		"summary": "A fast, chaotic weekend sprint where working prototypes beat slide decks. Preview listing for future expansion.",
		"reward_label": "Maker Credits & Mentorship"
	},
	{
		"id": "founders_stage_pitch",
		"name": "Founders' Stage Seed Pitch",
		"category": "Startup Idea Pitching",
		"organiser": "Harbourview Angels Forum (Fictional)",
		"theme": "Pre-Seed Ventures Across Any Sector",
		"eligibility": "Early founders with an initial user signal or pilot plan.",
		"deadline": "Applications Open — Q2 Cycle",
		"format": "Deck Review → Investor Fireside Pitch",
		"requirements": [
			"10-slide pitch deck",
			"Customer discovery notes",
			"12-month milestone plan"
		],
		"status": "PREVIEW",
		"status_color": "#8c7df6",
		"weights": {
			"evidence_research": 0.25,
			"feasibility": 0.20,
			"presentation": 0.25,
			"response_quality": 0.30
		},
		"summary": "High-speed pitching in front of sceptical investors who care about distribution and runway. Preview listing for future expansion.",
		"reward_label": "Seed Readiness Office Hours"
	},
	{
		"id": "civic_plan_cup",
		"name": "Civic Enterprise Plan Cup",
		"category": "Business Plan Competition",
		"organiser": "Metro Commerce Alliance (Fictional)",
		"theme": "Sustainable Urban Micro-Enterprises",
		"eligibility": "Individuals or teams presenting a viable 24-month operating model.",
		"deadline": "Preview — Coming Soon",
		"format": "Written Business Plan → Financial Defence",
		"requirements": [
			"Revenue & cost breakdown",
			"Risk matrix",
			"Operational timeline"
		],
		"status": "PREVIEW",
		"status_color": "#4fc4b4",
		"weights": {
			"feasibility": 0.30,
			"evidence_research": 0.25,
			"impact": 0.20,
			"response_quality": 0.25
		},
		"summary": "Deep scrutiny on unit economics, procurement cycles, and realistic growth. Preview listing for future expansion.",
		"reward_label": "Advisory Retainer & Demo Booth"
	},
	{
		"id": "green_impact_fellowship",
		"name": "Green Neighbours Impact Fellowship",
		"category": "Social Impact Challenge",
		"organiser": "Commons Forward Foundation (Fictional)",
		"theme": "Community-Led Waste & Water Resilience",
		"eligibility": "Community builders, nonprofits, and social entrepreneurs.",
		"deadline": "Preview — Next Quarter",
		"format": "Impact Essay → Community Panel Interview",
		"requirements": [
			"Stakeholder impact map",
			"Community feedback log",
			"Measurement framework"
		],
		"status": "PREVIEW",
		"status_color": "#55c98f",
		"weights": {
			"problem_understanding": 0.25,
			"impact": 0.30,
			"evidence_research": 0.20,
			"response_quality": 0.25
		},
		"summary": "Judged heavily on lived community needs, equitable outcomes, and measurable change. Preview listing for future expansion.",
		"reward_label": "Community Pilot Stipend"
	}
]

const IDEA_PRESETS := [
	{
		"id": "sortwise_bins",
		"title": "SortWise — Ward-Level Smart Segregation",
		"pillar": "Segregation & Route Discipline",
		"target_user": "Municipal sanitation supervisors & apartment associations",
		"problem": "Overflowing mixed-waste bins force collection trucks to make redundant trips and send recyclable material straight to landfills because households rarely know what gets rejected.",
		"solution": "A lightweight QR-tagged pickup log and route alert dashboard that flags high-contamination zones, guides residents with simple visual sorting cards, and helps supervisors rebalance trucks daily."
	},
	{
		"id": "loopdrop_market",
		"title": "LoopDrop — Hyperlocal Recyclables Network",
		"pillar": "Circular Incentives & Reuse",
		"target_user": "Neighbourhood households, informal collectors & local recyclers",
		"problem": "Clean dry waste often loses value before it reaches a recycler because pickup timing is unpredictable and informal waste collectors lack transparent route demand.",
		"solution": "A WhatsApp-friendly pickup scheduling tool connecting households with registered local collectors, publishing fair daily material rates and batching pickups by street to cut travel cost."
	},
	{
		"id": "binpulse_lite",
		"title": "BinPulse Lite — Predictive Overflow Alerts",
		"pillar": "Operational Efficiency",
		"target_user": "City waste operations teams & market committees",
		"problem": "Fixed collection schedules leave quiet bins empty on some days while busy commercial markets overflow by noon, driving public complaints and wasted fuel.",
		"solution": "A low-cost reporting layer combining quick photo check-ins from street staff with simple fill-pattern tracking so supervisors dispatch trucks where overflow risk is actually highest."
	}
]


static func get_competition(comp_id: String) -> Dictionary:
	for item in LISTINGS:
		if str(item["id"]) == comp_id:
			return item
	return LISTINGS[0]


static func get_idea_preset(idea_id: String) -> Dictionary:
	for item in IDEA_PRESETS:
		if str(item["id"]) == idea_id:
			return item
	return IDEA_PRESETS[0]
