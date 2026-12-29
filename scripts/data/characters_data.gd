class_name CharactersData
extends RefCounted
## Original fictional characters for THE PITCH.
## No real-world identities are used.

const CAST := {
	"dev": {
		"id": "dev",
		"name": "Rohan Menon",
		"short_name": "Rohan",
		"role": "Technical Developer",
		"category": "teammate",
		"tagline": "Builds things that survive real-world mess.",
		"personality": "Calm, blunt, fiercely practical. allergic to buzzwords and brittle demos.",
		"strengths": "Systems architecture, rapid prototyping, honest feasibility checks.",
		"weaknesses": "Can undersell the vision and dismiss bold UX ideas too quickly.",
		"motivation": "Wants to ship something sanitation teams actually keep using six months later.",
		"opinion": "Most waste apps fail because nobody maintains the data pipeline after week two.",
		"dialogue_style": "Short, grounded, asks 'how does this fail?'",
		"accent": "#4fc4b4",
		"skin": "#c8956e",
		"hair": "#1c1f2e",
		"outfit": "#264653",
		"glasses": true,
		"hair_style": "short"
	},
	"designer": {
		"id": "designer",
		"name": "Ananya Rao",
		"short_name": "Ananya",
		"role": "Creative Designer",
		"category": "teammate",
		"tagline": "Turns dry civic problems into stories people care about.",
		"personality": "Energetic, expressive, deeply observant about human habits.",
		"strengths": "Storytelling, user flows, pitch visuals, memorable product framing.",
		"weaknesses": "Sometimes stretches scope past what can be built before a deadline.",
		"motivation": "Wants citizens to feel pride, not guilt, when changing daily habits.",
		"opinion": "If residents hate opening the app, the cleanest routing algorithm in the world won't save you.",
		"dialogue_style": "Vivid, empathetic, thinks in scenes and momentum.",
		"accent": "#eab365",
		"skin": "#d6a47f",
		"hair": "#2c1d24",
		"outfit": "#6f4e7c",
		"glasses": false,
		"hair_style": "bob"
	},
	"strategist": {
		"id": "strategist",
		"name": "Kabir Sethi",
		"short_name": "Kabir",
		"role": "Business & Marketing Strategist",
		"category": "teammate",
		"tagline": "Finds who pays, who blocks, and why timing matters.",
		"personality": "Composed, diplomatic, sharp about incentives and numbers.",
		"strengths": "Unit economics, municipal positioning, stakeholder negotiation.",
		"weaknesses": "Can optimize too early for optics before the core product is proven.",
		"motivation": "Wants a civic venture that can actually sustain itself without constant grants.",
		"opinion": "Great impact ideas die in procurement offices because nobody framed the budget win.",
		"dialogue_style": "Structured, persuasive, asks 'who says yes first?'",
		"accent": "#8c7df6",
		"skin": "#b9845d",
		"hair": "#1f1d28",
		"outfit": "#2d3561",
		"glasses": false,
		"hair_style": "parted"
	},
	"judge_mentor": {
		"id": "judge_mentor",
		"name": "Dr. Meera Nair",
		"short_name": "Dr. Nair",
		"role": "Supportive Mentor • Urban Policy Researcher",
		"category": "judge",
		"tagline": "Looks for empathy, clarity, and real human impact.",
		"personality": "Warm but incisive. Wants founders to succeed by listening harder.",
		"strengths": "Municipal operations, community adoption, long-term policy impact.",
		"weaknesses": "Can be forgiving on early business-model gaps.",
		"motivation": "Finds teams humble enough to learn from field workers.",
		"opinion": "Every city already has informal heroes doing the hard work. Start by respecting them.",
		"dialogue_style": "Thoughtful, encouraging, probes human consequences.",
		"accent": "#55c98f",
		"skin": "#b67e58",
		"hair": "#2f2a35",
		"outfit": "#2b5856",
		"glasses": true,
		"hair_style": "bun"
	},
	"judge_tech": {
		"id": "judge_tech",
		"name": "Arjun Deshmukh",
		"short_name": "Arjun",
		"role": "Strict Technical Evaluator • Systems Architect",
		"category": "judge",
		"tagline": "Tests edge cases, data quality, and failure modes.",
		"personality": "Analytical, measured, unimpressed by glossy mockups.",
		"strengths": "Scalability, sensor/software reliability, operational realism.",
		"weaknesses": "Gives little credit for vision without concrete architecture.",
		"motivation": "Protects city budgets from fragile pilot software.",
		"opinion": "Show me what breaks on a rainy Tuesday morning when half the bins are offline.",
		"dialogue_style": "Crisp, technical, focuses on failure points.",
		"accent": "#4fc4b4",
		"skin": "#c28c64",
		"hair": "#1b1d29",
		"outfit": "#2a324b",
		"glasses": true,
		"hair_style": "short"
	},
	"judge_investor": {
		"id": "judge_investor",
		"name": "Sonia Kulkarni",
		"short_name": "Sonia",
		"role": "Sceptical Investor • Impact Fund Partner",
		"category": "judge",
		"tagline": "Separates compelling stories from fundable businesses.",
		"personality": "Direct, quick-witted, allergically sceptical of vague claims.",
		"strengths": "Adoption economics, moat, competitive reality, discipline.",
		"weaknesses": "Impatient with long preambles.",
		"motivation": "Backs teams that know what they don't know — and prove it quickly.",
		"opinion": "Ambition is free in a pitch room. Evidence costs effort.",
		"dialogue_style": "Sharp, concise, cuts straight to the trade-off.",
		"accent": "#e0746b",
		"skin": "#d19c78",
		"hair": "#261b24",
		"outfit": "#4a2538",
		"glasses": false,
		"hair_style": "bob"
	},
	"narrator": {
		"id": "narrator",
		"name": "",
		"short_name": "Story",
		"role": "",
		"category": "system",
		"accent": "#7c6cf0",
		"skin": "#c8956e",
		"hair": "#1c1f2e",
		"outfit": "#1d213d",
		"glasses": false,
		"hair_style": "short"
	}
}

const TEAMMATE_IDS := ["dev", "designer", "strategist"]
const JUDGE_IDS := ["judge_mentor", "judge_tech", "judge_investor"]


static func get_character(char_id: String) -> Dictionary:
	return CAST.get(char_id, CAST["narrator"])
