extends RefCounted

enum Role { ROOKIE, PICKPOCKET, BURGLAR, CON, HACKER, JEWEL }
enum Venue { JEWELRY, CASINO }

const JOBS := [
	{"name": "Jewelry Store", "prize": "Royal Diamond", "icon": "diamond",
		"costs": [5000, 15000, 30000], "steps": ["Cut the glass", "Crack the safe", "Take the gem"],
		"info": "Collect all four gems for a burst of double gem production."},
	{"name": "Casino", "prize": "Golden Slot Machine", "icon": "chip",
		"costs": [8500, 24500, 55000], "steps": ["Cut the lights", "Lift the cage", "Roll it out"],
		"info": "Wild payouts. Grab patrol chips for 7s of double loot."},
]

const ROLES := [
	{"id": "rookie", "name": "Rookie", "cost": 100, "speed": 107, "interval": 5.6,
		"info": "Hire three to boost all rookie loot by 50%."},
	{"id": "pickpocket", "name": "Pickpocket", "cost": 250, "speed": 163, "interval": 3.7,
		"info": "Quick, frequent drops for longer combos."},
	{"id": "burglar", "name": "Burglar", "cost": 400, "speed": 88, "interval": 7.8,
		"info": "Big hauls. Burns 50% more supplies."},
	{"id": "con", "name": "Con Artist", "cost": 500, "speed": 117, "interval": 6.6,
		"info": "Lowers suspicion with a show every 25s."},
	{"id": "hacker", "name": "Hacker", "cost": 750, "speed": 94, "interval": 6.0,
		"info": "Jams patrols and drones every 22s."},
	{"id": "jewel", "name": "Jewel Thief", "cost": 1000, "speed": 103, "interval": 9.4,
		"info": "Steals rare gems and precious diamonds."},
]
const RANKS := ["Rookie", "Pro", "Veteran", "Legend"]
const HEAT_STATES := ["Undetected", "Suspicious", "Investigating", "High alert", "Lockdown"]
const HEAT_BONUS := [1.0, 1.25, 1.5, 2.0, 3.0]
const GADGET_AT := [750, 2500, 6500, 14000, 27000, 48000, 80000]
const CREW_MAX := 24
const BAG_COST := 10
const SMOKE_TIME := 32.0
const GEMS := ["ruby", "emerald", "sapphire", "diamond"]

const GADGETS := {
	"magnet": {"name": "Sticky Fingers", "icon": "magnet",
		"info": "Double your swipe reach. Scoop up loot from farther away."},
	"espresso": {"name": "Double Espresso", "icon": "coffee",
		"info": "Move and steal 40% faster. Burn through supplies 30% faster."},
	"bag": {"name": "Bottomless Bag", "icon": "bag",
		"info": "Each new supply bag holds six refills instead of three."},
	"dirty": {"name": "Dirty Money", "icon": "cash",
		"info": "Double coin and cash drops in value. Thefts raise suspicion 30% faster."},
	"ghost": {"name": "Ghost Crew", "icon": "ghost",
		"info": "New recruits slip past security for their first 30 seconds."},
	"overtime": {"name": "Overtime", "icon": "time",
		"info": "New loot stays on the floor three times longer."},
	"inside": {"name": "Inside Job", "icon": "gold",
		"info": "Every patrol you stop drops a stash of gold."},
	"signing": {"name": "Signing Bonus", "icon": "ticket",
		"info": "Every fifth hire is free, including specialists. Past hires count."},
	"hands": {"name": "Diamond Hands", "icon": "diamond",
		"info": "Every twentieth pickup is worth at least $1,000."},
	"jail": {"name": "Getaway Key", "icon": "key",
		"info": "Automatically free the next three captured thieves."},
	"smoke": {"name": "Smoke Screen", "icon": "smoke",
		"info": "Recharge your smoke bomb twice as fast. Get one instantly."},
	"star": {"name": "Top Earner", "icon": "star",
		"info": "Your most experienced thief earns triple on every haul."},
}

const ACCOMPLICES := {
	"driver": {"name": "The Driver", "icon": "van", "cost": 0,
		"info": "Adds 15 seconds to your final getaway."},
	"fence": {"name": "The Fence", "icon": "cash", "cost": 0,
		"info": "Adds 15% to the value of all loot."},
	"mechanic": {"name": "The Mechanic", "icon": "bag", "cost": 0,
		"info": "Drops a free supply bag every 45s."},
	"lawyer": {"name": "The Lawyer", "icon": "key", "cost": 0,
		"info": "Frees a captured thief once per minute."},
	"magpie": {"name": "The Magpie", "icon": "ruby", "cost": 12,
		"info": "Scoops up gems you leave for two seconds."},
	"recruiter": {"name": "The Recruiter", "icon": "ticket", "cost": 48,
		"info": "Sends a free rookie every 75s."},
}
const SYNERGIES := {
	"small": {"name": "Small-Time Crime", "icon": "coin",
		"info": "3 rookies: rookie loot is worth 50% more."},
	"ghost": {"name": "Ghost Protocol", "icon": "ghost",
		"info": "Hacker + Con Artist: 25% less suspicion from thefts."},
	"five": {"name": "Ocean's Five", "icon": "star",
		"info": "5 different roles: all loot is worth 25% more."},
	"chaos": {"name": "Organized Chaos", "icon": "bolt",
		"info": "10 rookies: rookies can leap to the next rank."},
	"relay": {"name": "Smash & Grab", "icon": "time",
		"info": "2 pickpockets + Burglar: loot lasts twice as long."},
}


static func money(amount: int) -> String:
	var digits := str(amount)
	var pos := digits.length() - 3
	while pos > 0:
		digits = digits.insert(pos, ",")
		pos -= 3
	return "$" + digits


static func clock(seconds: float) -> String:
	var whole := maxi(0, floori(seconds))
	return "%d:%02d" % [whole / 60, whole % 60]
