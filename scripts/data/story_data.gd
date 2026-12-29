class_name StoryData
extends RefCounted
## Data-driven visual novel sequences for THE SHORTLIST (Future Cities Innovation Challenge).
## Keeps narrative content completely separate from UI and gameplay logic.

const SEQUENCES := {
	"intro_story": {
		"title": "A Quiet Workspace, A Loud City",
		"backdrop": "workspace",
		"next_screen": "idea_workshop",
		"nodes": [
			{
				"speaker": "narrator",
				"text": "Monday morning. Rain taps against the glass of a borrowed coworking desk. Outside, the city's morning garbage truck idles beside an overflowing corner bin — again."
			},
			{
				"speaker": "narrator",
				"text": "Across your laptop screen sits a fresh tab: the Future Cities Innovation Challenge. Three judges. One urban problem. A real shortlist — no guaranteed spot on stage."
			},
			{
				"speaker": "narrator",
				"text": "You already have the spark of a digital waste-management idea. Before you write a single slide, how do you want to anchor this entire project?",
				"choices": [
					{
						"label": "Start by talking to people who handle waste every morning",
						"tag": "Evidence & Empathy",
						"consequence_summary": "Grounded in field reality. Better clarity and proof, though slightly more conventional.",
						"effects": {"evidence_quality": 10, "idea_clarity": 8, "creativity": -2, "preparation_quality": 5},
						"set_flags": {"field_visited": true, "intro_approach": "field"}
					},
					{
						"label": "Design a bold, memorable citizen experience first",
						"tag": "High Creativity",
						"consequence_summary": "Stronger creative spark and differentiation, with added risk around practical proof.",
						"effects": {"creativity": 12, "idea_clarity": 4, "evidence_quality": -4},
						"set_flags": {"intro_approach": "vision"}
					},
					{
						"label": "Map the municipal budget and route costs before building",
						"tag": "Pragmatic Strategy",
						"consequence_summary": "Appeals to operators and investors early, though the human story needs care.",
						"effects": {"preparation_quality": 9, "evidence_quality": 6, "creativity": -3, "judge_confidence": 4},
						"set_flags": {"cited_baseline_data": true, "intro_approach": "ops"}
					}
				]
			},
			{
				"speaker": "narrator",
				"text": "Good. Every founder claims they care about urban waste — what separates a shortlist contender is what you choose to verify before anyone watches you pitch."
			}
		]
	},

	"prep_disagreement": {
		"title": "Five Days to Competition Day",
		"backdrop": "team_meeting",
		"next_screen": "competition_day",
		"nodes": [
			{
				"speaker": "narrator",
				"text": "You made the shortlist. The celebration lasts ten minutes before the real work starts: five days to turn a promising application into a five-minute pitch that survives hostile questions."
			},
			{
				"speaker": "narrator",
				"condition": {"mode": "solo"},
				"text": "Working solo means nobody talks over your vision — and nobody catches your blind spots automatically. You stare at the draft pitch and realize you can only polish one promise before stage day.",
				"choices": [
					{
						"label": "Cut the flashy features and frame a tight one-ward pilot",
						"tag": "Disciplined Scope",
						"consequence_summary": "Stronger feasibility and preparation, slightly less wow-factor.",
						"effects": {"preparation_quality": 10, "idea_clarity": 7, "creativity": -3, "competition_performance": 6},
						"set_flags": {"chose_pilot_scope": true}
					},
					{
						"label": "Keep the ambitious city-wide vision to stand out on stage",
						"tag": "Big Swing",
						"consequence_summary": "Memorable pitch energy, but invites tough technical scrutiny.",
						"effects": {"creativity": 11, "competition_performance": 4, "preparation_quality": -4},
						"set_flags": {"overpromised_scope": true}
					},
					{
						"label": "Spend the weekend gathering sharper baseline numbers",
						"tag": "Proof First",
						"consequence_summary": "Evidence improves meaningfully, though rehearsal time runs tight.",
						"effects": {"evidence_quality": 11, "judge_confidence": 5, "preparation_quality": -3},
						"set_flags": {"cited_baseline_data": true}
					}
				]
			},
			{
				"speaker": "designer",
				"condition": {"mode": "team", "has_teammate": "designer"},
				"text": "Listen — judges sit through twenty identical dashboards. If we open with a live neighbourhood leaderboard and recycling rewards, they'll actually remember us."
			},
			{
				"speaker": "dev",
				"condition": {"mode": "team", "has_teammate": "dev"},
				"text": "And when one sensor stops reporting or a resident uploads junk photos, that leaderboard becomes a joke. We should strip the demo down to reliable route alerts."
			},
			{
				"speaker": "strategist",
				"condition": {"mode": "team", "has_teammate": "strategist"},
				"text": "You're both missing the gatekeeper. The municipality doesn't hand out grants for cool rewards — they buy things that cut complaints and truck fuel."
			},
			{
				"speaker": "narrator",
				"condition": {"mode": "team"},
				"text": "The table goes quiet. Everybody wants the same team to win — they just disagree on what winning looks like. Your call shapes both the deck and how much your team still trusts your leadership.",
				"choices": [
					{
						"label": "Build a compromise: core route pilot first, rewards teased as Phase 2",
						"tag": "Balanced Trade-Off",
						"consequence_summary": "Keeps scope realistic and respects everyone's lane, without extreme flair.",
						"effects": {"team_coordination": 10, "preparation_quality": 8, "idea_clarity": 6, "creativity": 2},
						"trust": {"dev": 8, "designer": 6, "strategist": 8},
						"set_flags": {"compromised_disagreement": true, "chose_pilot_scope": true}
					},
					{
						"label": "Back the technical core and cut the citizen rewards completely",
						"tag": "Feasibility First",
						"consequence_summary": "Technical credibility jumps, while Ananya feels sidelined.",
						"effects": {"preparation_quality": 9, "evidence_quality": 5, "creativity": -6, "team_coordination": -3},
						"trust": {"dev": 12, "designer": -10, "strategist": 4},
						"set_flags": {"sided_with_tech": true, "chose_pilot_scope": true}
					},
					{
						"label": "Push the bold visual rewards story across the whole city",
						"tag": "High Ambition",
						"consequence_summary": "Boosts stage creativity, yet risks overpromising and frustrating Rohan.",
						"effects": {"creativity": 11, "competition_performance": 4, "preparation_quality": -5, "team_coordination": -4},
						"trust": {"dev": -11, "designer": 12, "strategist": -4},
						"set_flags": {"overpromised_scope": true}
					},
					{
						"label": "End the debate fast — 'We stick to my original draft and move on'",
						"tag": "Authoritative Push",
						"consequence_summary": "Saves rehearsal time today, but fractures trust and alignment.",
						"effects": {"preparation_quality": 2, "team_coordination": -12},
						"trust": {"dev": -10, "designer": -9, "strategist": -8},
						"set_flags": {"ignored_disagreement": true}
					}
				]
			},
			{
				"speaker": "dev",
				"condition": {"flag": "ignored_disagreement", "has_teammate": "dev"},
				"text": "Fine. It's your deck. Just don't look at me when the technical judge starts poking at the assumptions."
			},
			{
				"speaker": "designer",
				"condition": {"flag": "compromised_disagreement", "has_teammate": "designer"},
				"text": "Phase 2 as a clear visual road-map... okay, I can sell that without lying about what's built today."
			},
			{
				"speaker": "narrator",
				"text": "The slides lock at midnight. Tomorrow, there is no undo button in front of the panel."
			}
		]
	},

	"competition_day_intro": {
		"title": "Auditorium Backstage",
		"backdrop": "auditorium",
		"next_screen": "pitch_screen",
		"nodes": [
			{
				"speaker": "narrator",
				"text": "A sharp hum fills the auditorium. Rows of folding chairs face a dark stage lit by a single warm spotlight. Three nameplates wait at the judges' table: Dr. Meera Nair, Arjun Deshmukh, and Sonia Kulkarni."
			},
			{
				"speaker": "judge_mentor",
				"text": "Before we start the timer, remember: we're not expecting perfection. We're looking for founders who understand the city they're trying to change."
			},
			{
				"speaker": "judge_investor",
				"text": "Five minutes on the clock, then we ask the questions you probably hoped we'd skip. Whenever you're ready."
			},
			{
				"speaker": "narrator",
				"text": "Your clicker rests warm in your palm. You take one last breath before stepping into the light."
			}
		]
	}
}

const PITCH_BEATS := [
	{
		"id": "pitch_open",
		"slide_title": "Slide 1 — The Opening Hook",
		"slide_subtitle": "You have 30 seconds to earn the judges' full attention.",
		"prompt": "How do you open your pitch to the Future Cities panel?",
		"choices": [
			{
				"label": "Tell a grounded story from a single overflowing street corner",
				"tag": "Human Clarity",
				"consequence_summary": "Resonates warmly with Dr. Nair and frames the real problem vividly.",
				"effects": {"idea_clarity": 7, "competition_performance": 6, "judge_confidence": 4},
				"set_flags": {"pitch_hook_story": true}
			},
			{
				"label": "Lead with baseline waste numbers and truck-trip inefficiency",
				"tag": "Evidence First",
				"consequence_summary": "Immediately grabs Sonia and Arjun's analytical focus.",
				"effects": {"evidence_quality": 6, "judge_confidence": 7, "creativity": -2},
				"set_flags": {"pitch_hook_data": true, "cited_baseline_data": true}
			},
			{
				"label": "Paint a bold picture of zero-waste smart neighbourhoods",
				"tag": "Visionary Opening",
				"consequence_summary": "Excites the room initially, though raises the bar for proof.",
				"effects": {"creativity": 8, "competition_performance": 4, "judge_confidence": -2},
				"set_flags": {"overpromised_scope": true}
			}
		]
	},
	{
		"id": "pitch_solution",
		"slide_title": "Slide 2 — Solution & Rollout",
		"slide_subtitle": "Make it concrete enough to picture on a real Tuesday morning.",
		"prompt": "Which strength of your digital waste-management system do you emphasize most?",
		"choices": [
			{
				"label": "Simple workflow that integrates with existing municipal trucks",
				"tag": "Operational Fit",
				"consequence_summary": "Earns strong feasibility respect from Arjun.",
				"effects": {"preparation_quality": 6, "judge_confidence": 6, "idea_clarity": 5},
				"set_flags": {"chose_pilot_scope": true}
			},
			{
				"label": "Resident-facing design that makes segregation effortless",
				"tag": "Adoption & UX",
				"consequence_summary": "Improves creativity and citizen appeal, leaves ops slightly lighter.",
				"effects": {"creativity": 7, "competition_performance": 5, "evidence_quality": -2}
			},
			{
				"label": "Data visibility for ward supervisors and transparent metrics",
				"tag": "Accountability",
				"consequence_summary": "Balances clarity and evidence cleanly.",
				"effects": {"evidence_quality": 7, "idea_clarity": 4, "judge_confidence": 5}
			}
		]
	},
	{
		"id": "pitch_ask",
		"slide_title": "Slide 3 — The Pilot Ask",
		"slide_subtitle": "Close clearly on what you actually want the city to commit.",
		"prompt": "What is your closing ask to the judges?",
		"choices": [
			{
				"label": "A bounded 90-day pilot in one ward with clear success metrics",
				"tag": "Measurable Pilot",
				"consequence_summary": "Signals maturity and realistic scope.",
				"effects": {"judge_confidence": 8, "competition_performance": 6, "preparation_quality": 5},
				"set_flags": {"chose_pilot_scope": true}
			},
			{
				"label": "City-wide rollout funding to capture momentum fast",
				"tag": "Aggressive Ask",
				"consequence_summary": "Bold ask that draws scepticism without heavy proof.",
				"effects": {"creativity": 4, "judge_confidence": -7, "competition_performance": -3},
				"set_flags": {"overpromised_scope": true}
			},
			{
				"label": "Co-design access with sanitation supervisors before scaling",
				"tag": "Collaborative",
				"consequence_summary": "Strong trust and empathy signal; slower commercial impression.",
				"effects": {"idea_clarity": 6, "team_coordination": 4, "judge_confidence": 4}
			}
		]
	}
]

const JUDGE_QUESTIONS := [
	{
		"id": "q_municipality",
		"judge_id": "judge_investor",
		"topic": "Adoption & Municipal Value",
		"question": "Why should a municipality adopt your solution instead of its existing waste-management system?",
		"rubrics": {
			"evidence": ["data", "baseline", "metric", "measure", "pilot", "audit", "track", "percent", "%", "fuel", "time"],
			"feasibility": ["existing", "truck", "route", "cost", "budget", "integrate", "ward", "phase", "low-cost", "month", "week"],
			"users": ["municipality", "city", "supervisor", "worker", "resident", "household", "bin"],
			"honesty": ["limit", "risk", "pilot", "start small", "test", "before scaling", "validate", "realistic"]
		},
		"choices": [
			{
				"label": "Explain the cost advantage and reduced wasted truck trips",
				"tag": "Cost Angle",
				"reaction": "Better — procurement listens to fuel and overtime savings. Just make sure those numbers survive a real audit.",
				"consequence_summary": "Directly addressed investor economics, though long-term evidence still matters.",
				"effects": {"judge_confidence": 6, "competition_performance": 5, "evidence_quality": 2}
			},
			{
				"label": "Present early research observations and measurable baseline gaps",
				"tag": "Evidence First",
				"reaction": "Good. Anchoring on observed misses instead of slogans puts you ahead of half the room.",
				"consequence_summary": "Strong evidence discipline boosted judge confidence noticeably.",
				"effects": {"judge_confidence": 9, "evidence_quality": 6, "competition_performance": 7},
				"set_flags": {"cited_baseline_data": true}
			},
			{
				"label": "Promise our platform completely replaces the legacy system",
				"tag": "Bold Replacement",
				"reaction": "No city throws away its entire operation overnight for an untested startup. That answer worries me.",
				"consequence_summary": "Overreaching claim weakened investor and technical confidence.",
				"effects": {"judge_confidence": -8, "competition_performance": -6, "creativity": 2},
				"set_flags": {"overpromised_scope": true}
			},
			{
				"label": "Acknowledge current limits and propose a low-risk one-ward pilot",
				"tag": "Honest Pilot",
				"reaction": "Disciplined answer. Knowing where you're unproven makes me trust the parts you claim work.",
				"consequence_summary": "Transparent limitations paired with a bounded pilot impressed the panel.",
				"effects": {"judge_confidence": 8, "preparation_quality": 5, "competition_performance": 6},
				"set_flags": {"chose_pilot_scope": true}
			}
		]
	},
	{
		"id": "q_data_failure",
		"judge_id": "judge_tech",
		"topic": "Reliability & Messy Realities",
		"question": "What happens when residents stop sorting waste correctly or your field data goes noisy and incomplete?",
		"rubrics": {
			"evidence": ["flag", "audit", "sample", "baseline", "metric", "verify", "check", "rate", "log"],
			"feasibility": ["fallback", "manual", "offline", "photo", "simple", "schedule", "supervisor", "route", "backup"],
			"users": ["resident", "household", "worker", "staff", "collector", "supervisor"],
			"honesty": ["will happen", "imperfect", "limit", "fail", "assume", "realistic", "trade-off", "expect"]
		},
		"choices": [
			{
				"label": "Build manual supervisor fallbacks so routes still run on bad data",
				"tag": "Resilient Design",
				"reaction": "Now you're thinking like an engineer. Graceful degradation beats brittle automation every time.",
				"consequence_summary": "Practical fallback architecture earned high technical respect.",
				"effects": {"judge_confidence": 9, "preparation_quality": 6, "competition_performance": 7}
			},
			{
				"label": "Use contamination flags to target feedback rather than punishing everyone",
				"tag": "Adaptive Loop",
				"reaction": "Sensible. Focusing effort on recurring hotspots is realistic operationally.",
				"consequence_summary": "Balanced operational response with fair UX thinking.",
				"effects": {"judge_confidence": 6, "idea_clarity": 5, "competition_performance": 5}
			},
			{
				"label": "Insist the app's reminders will keep compliance close to 100%",
				"tag": "Unsupported Claim",
				"reaction": "You and I both know human compliance isn't 100%. Never defend a fragile assumption on stage.",
				"consequence_summary": "Dismissing the failure mode lowered technical confidence sharply.",
				"effects": {"judge_confidence": -9, "evidence_quality": -4, "competition_performance": -6}
			},
			{
				"label": "Admit behaviour drift is real and test recovery during week 1–4 of the pilot",
				"tag": "Honest Validation",
				"reaction": "Good — treating noisy data as a test condition rather than a surprise is the right instinct.",
				"consequence_summary": "Honest framing earned trust without pretending the issue doesn't exist.",
				"effects": {"judge_confidence": 7, "evidence_quality": 5, "competition_performance": 5}
			}
		]
	},
	{
		"id": "q_human_load",
		"judge_id": "judge_mentor",
		"topic": "Human Workload & Adoption",
		"question": "Who carries the extra work on day one — sanitation workers, residents, or your team?",
		"rubrics": {
			"evidence": ["shadow", "interview", "test", "measure", "minutes", "seconds", "feedback", "pilot", "observe"],
			"feasibility": ["training", "simple", "one-tap", "language", "existing", "shift", "support", "onboard"],
			"users": ["sanitation", "worker", "collector", "resident", "household", "team", "supervisor"],
			"honesty": ["burden", "extra", "limit", "risk", "trade-off", "friction", "honest", "transition"]
		},
		"choices": [
			{
				"label": "Our team absorbs the early setup so frontline workers keep their rhythm",
				"tag": "Worker Respect",
				"reaction": "That shows genuine care for the people doing the hardest job. Just plan how you hand it over cleanly.",
				"consequence_summary": "Strong empathy and realistic onboarding; note the team workload trade-off.",
				"effects": {"judge_confidence": 8, "idea_clarity": 5, "preparation_quality": 3, "competition_performance": 6}
			},
			{
				"label": "Keep frontline input to a single quick check-in while supervisors review trends",
				"tag": "Low-Friction Flow",
				"reaction": "Practical and respectful. Any extra minute per stop adds up fast across a whole ward.",
				"consequence_summary": "Smart workload balance resonated with both mentor and technical judges.",
				"effects": {"judge_confidence": 7, "preparation_quality": 6, "competition_performance": 6}
			},
			{
				"label": "Expect residents and workers to adapt quickly once they see the value",
				"tag": "Optimistic",
				"reaction": "Value doesn't erase friction on a rushed morning. Don't underestimate habit change.",
				"consequence_summary": "Glossed over transition effort, softening confidence.",
				"effects": {"judge_confidence": -5, "competition_performance": -4, "idea_clarity": -2}
			},
			{
				"label": "Co-design the first checklist with workers and drop steps they hate",
				"tag": "Participatory",
				"reaction": "Exactly the mindset a city needs. You learn far faster beside the truck than behind a whiteboard.",
				"consequence_summary": "High empathy and real-world clarity strengthened Dr. Nair's support.",
				"effects": {"judge_confidence": 8, "evidence_quality": 4, "idea_clarity": 5, "competition_performance": 6},
				"set_flags": {"field_visited": true}
			}
		]
	},
	{
		"id": "q_kill_switch",
		"judge_id": "judge_investor",
		"topic": "Self-Awareness & Pivot Criteria",
		"question": "Six months from now, what hard signal would convince you to shut this down or pivot?",
		"rubrics": {
			"evidence": ["percent", "%", "metric", "number", "retention", "usage", "drop", "baseline", "cost", "data"],
			"feasibility": ["six months", "90 days", "pilot", "ward", "budget", "renew", "pay", "contract"],
			"users": ["municipality", "resident", "worker", "supervisor", "user", "team"],
			"honesty": ["pivot", "stop", "wrong", "fail", "kill", "assumption", "abandon", "listen"]
		},
		"choices": [
			{
				"label": "If workers stop logging after week four or overflow drops under 10%, we pivot",
				"tag": "Clear Threshold",
				"reaction": "Finally, a founder who defines failure before spending somebody else's money. Impressive.",
				"consequence_summary": "Sharp falsifiable metric impressed the entire panel.",
				"effects": {"judge_confidence": 10, "evidence_quality": 6, "competition_performance": 8}
			},
			{
				"label": "If the municipality won't commit a budget owner after the pilot, we shift buyers",
				"tag": "Commercial Honesty",
				"reaction": "Good instinct. Pilots without a buyer are just expensive hobbies.",
				"consequence_summary": "Clear commercial awareness earned investor confidence.",
				"effects": {"judge_confidence": 8, "preparation_quality": 4, "competition_performance": 6}
			},
			{
				"label": "We wouldn't quit — urban waste is too important to stop trying",
				"tag": "Unfalsifiable Grit",
				"reaction": "Commitment to the problem is admirable. Stubbornly refusing to question your solution is not.",
				"consequence_summary": "Sounded defensive instead of analytical under pressure.",
				"effects": {"judge_confidence": -7, "competition_performance": -5}
			},
			{
				"label": "We'll judge honestly by pairing worker feedback with repeat collection costs",
				"tag": "Balanced Signal",
				"reaction": "Fair combination of human and economic reality. Keep sharpening the exact cutoffs.",
				"consequence_summary": "Thoughtful, grounded reflection closed the panel on a steady note.",
				"effects": {"judge_confidence": 6, "idea_clarity": 4, "competition_performance": 5}
			}
		]
	}
]
