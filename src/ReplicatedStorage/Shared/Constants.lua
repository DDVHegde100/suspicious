--[[
	Global game constants shared between server and client.
]]

local Constants = {}

Constants.GAME_NAME = "Suspicious"
Constants.GAME_VERSION = "1.0.0"

-- Round phases
Constants.Phase = {
	Lobby = "Lobby",
	Starting = "Starting",
	Active = "Active",
	Meeting = "Meeting",
	Voting = "Voting",
	Results = "Results",
	Intermission = "Intermission",
}

-- Player roles
Constants.Role = {
	Civilian = "Civilian",
	Agent = "Agent",
	Spectator = "Spectator",
}

-- Mission categories
Constants.MissionCategory = {
	Movement = "Movement",
	Interaction = "Interaction",
	Social = "Social",
	Environmental = "Environmental",
	Timed = "Timed",
}

-- Side activity types (harmless decoys for all players)
Constants.SideActivityType = {
	Vending = "Vending",
	FeedDucks = "FeedDucks",
	CollectLitter = "CollectLitter",
	WaterFlowers = "WaterFlowers",
	Photograph = "Photograph",
	Recycle = "Recycle",
	Dance = "Dance",
	DeliverMail = "DeliverMail",
	VisitLandmark = "VisitLandmark",
}

-- World event types
Constants.WorldEventType = {
	Rain = "Rain",
	PowerOutage = "PowerOutage",
	Festival = "Festival",
	FireDrill = "FireDrill",
	NPCParade = "NPCParade",
	TrainArrival = "TrainArrival",
	PoliceInspection = "PoliceInspection",
	RoadClosure = "RoadClosure",
}

-- Progression reward types
Constants.RewardType = {
	Coins = "Coins",
	Experience = "Experience",
	Title = "Title",
	Cosmetic = "Cosmetic",
	Trophy = "Trophy",
	Achievement = "Achievement",
}

-- DataStore keys
Constants.DataStore = {
	PlayerProfile = "Suspicious_PlayerProfile_v1",
	Leaderboards = "Suspicious_Leaderboards_v1",
	Seasonal = "Suspicious_Seasonal_v1",
}

-- Remote event names (created at runtime by RemoteRegistry)
Constants.RemoteNames = {
	-- Round state
	RoundStateChanged = "RoundStateChanged",
	RoleAssigned = "RoleAssigned",
	TimerUpdate = "TimerUpdate",

	-- Missions
	MissionAssigned = "MissionAssigned",
	MissionProgress = "MissionProgress",
	MissionCompleted = "MissionCompleted",

	-- Accusations & meetings
	AccusationSubmitted = "AccusationSubmitted",
	AccusationResult = "AccusationResult",
	MeetingCalled = "MeetingCalled",
	MeetingVote = "MeetingVote",
	MeetingResults = "MeetingResults",

	-- Side activities
	SideActivityStarted = "SideActivityStarted",
	SideActivityCompleted = "SideActivityCompleted",

	-- World events
	WorldEventStarted = "WorldEventStarted",
	WorldEventEnded = "WorldEventEnded",

	-- Security
	SuspicionUpdated = "SuspicionUpdated",
	CCTVAlert = "CCTVAlert",

	-- Progression
	ProfileUpdated = "ProfileUpdated",
	AchievementUnlocked = "AchievementUnlocked",
	ChallengeProgress = "ChallengeProgress",

	-- UI requests (client -> server)
	RequestAccusation = "RequestAccusation",
	RequestMeeting = "RequestMeeting",
	RequestVote = "RequestVote",
	RequestSideActivity = "RequestSideActivity",
	RequestPurchase = "RequestPurchase",
	RequestEquipCosmetic = "RequestEquipCosmetic",
}

-- CollectionService tags used across the map
Constants.Tags = {
	MissionTarget = "MissionTarget",
	SideActivity = "SideActivity",
	Landmark = "Landmark",
	CCTVCamera = "CCTVCamera",
	SecurityRoom = "SecurityRoom",
	NPCGuard = "NPCGuard",
	MapModule = "MapModule",
	District = "District",
	Interactable = "Interactable",
	SpawnPoint = "SpawnPoint",
	MeetingTable = "MeetingTable",
	VendingMachine = "VendingMachine",
	Bench = "Bench",
	Bell = "Bell",
	Fountain = "Fountain",
	Tree = "Tree",
}

-- Map district identifiers
Constants.District = {
	Park = "Park",
	Library = "Library",
	Cafe = "Cafe",
	Museum = "Museum",
	Rooftop = "Rooftop",
	Playground = "Playground",
	Apartment = "Apartment",
	Office = "Office",
	Market = "Market",
	Bridge = "Bridge",
	Fountain = "Fountain",
	Plaza = "Plaza",
}

return Constants
