--[[
	Mission definitions organized by category with weighted difficulty.
	Add new missions here — MissionService reads this config at runtime.
]]

local Constants = require(script.Parent.Parent.Constants)

local MissionConfig = {}

--- Returns all mission definitions.
--- @return { Types.MissionDefinition }
function MissionConfig.getAll(): { any }
	return MissionConfig.Definitions
end

--- Returns missions filtered by category.
--- @param category string
--- @return { Types.MissionDefinition }
function MissionConfig.getByCategory(category: string): { any }
	local result = {}
	for _, mission in MissionConfig.Definitions do
		if mission.Category == category then
			table.insert(result, mission)
		end
	end
	return result
end

--- Returns a mission definition by id.
--- @param id string
--- @return Types.MissionDefinition?
function MissionConfig.getById(id: string): any?
	for _, mission in MissionConfig.Definitions do
		if mission.Id == id then
			return mission
		end
	end
	return nil
end

MissionConfig.Definitions = {
	-- MOVEMENT
	{
		Id = "stand_under_tree",
		Name = "Shade Seeker",
		Description = "Stand under a tree for 15 seconds.",
		Category = Constants.MissionCategory.Movement,
		Difficulty = 1,
		Weight = 10,
		Duration = 15,
		TargetTag = Constants.Tags.Tree,
		RequiredAction = "StayNear",
	},
	{
		Id = "walk_backwards",
		Name = "Reverse Route",
		Description = "Walk backwards for 20 seconds.",
		Category = Constants.MissionCategory.Movement,
		Difficulty = 2,
		Weight = 8,
		Duration = 20,
		RequiredAction = "WalkBackwards",
	},
	{
		Id = "avoid_jumping",
		Name = "Keep Your Feet",
		Description = "Avoid jumping for 60 seconds.",
		Category = Constants.MissionCategory.Movement,
		Difficulty = 2,
		Weight = 7,
		Duration = 60,
		RequiredAction = "NoJump",
	},
	{
		Id = "visit_rooftop",
		Name = "High Ground",
		Description = "Reach the rooftop district.",
		Category = Constants.MissionCategory.Movement,
		Difficulty = 3,
		Weight = 6,
		TargetDistrict = Constants.District.Rooftop,
		RequiredAction = "EnterDistrict",
	},
	{
		Id = "cross_bridge",
		Name = "Bridge Crossing",
		Description = "Cross the bridge twice.",
		Category = Constants.MissionCategory.Movement,
		Difficulty = 2,
		Weight = 8,
		TargetDistrict = Constants.District.Bridge,
		RequiredAction = "EnterDistrict",
		Target = 2,
	},

	-- INTERACTION
	{
		Id = "sit_on_bench",
		Name = "Take a Seat",
		Description = "Sit on a bench for 10 seconds.",
		Category = Constants.MissionCategory.Interaction,
		Difficulty = 1,
		Weight = 10,
		Duration = 10,
		TargetTag = Constants.Tags.Bench,
		RequiredAction = "SitNear",
	},
	{
		Id = "ring_bell",
		Name = "Ring the Bell",
		Description = "Ring a bell.",
		Category = Constants.MissionCategory.Interaction,
		Difficulty = 2,
		Weight = 8,
		TargetTag = Constants.Tags.Bell,
		RequiredAction = "Interact",
	},
	{
		Id = "use_vending",
		Name = "Quick Snack",
		Description = "Use a vending machine.",
		Category = Constants.MissionCategory.Interaction,
		Difficulty = 1,
		Weight = 9,
		TargetTag = Constants.Tags.VendingMachine,
		RequiredAction = "Interact",
	},
	{
		Id = "visit_library",
		Name = "Bookworm",
		Description = "Enter the library.",
		Category = Constants.MissionCategory.Interaction,
		Difficulty = 2,
		Weight = 7,
		TargetDistrict = Constants.District.Library,
		RequiredAction = "EnterDistrict",
	},
	{
		Id = "visit_museum",
		Name = "Art Critic",
		Description = "Visit the museum.",
		Category = Constants.MissionCategory.Interaction,
		Difficulty = 2,
		Weight = 7,
		TargetDistrict = Constants.District.Museum,
		RequiredAction = "EnterDistrict",
	},

	-- SOCIAL
	{
		Id = "follow_player",
		Name = "Shadow",
		Description = "Follow another player for 30 seconds (stay within 8 studs).",
		Category = Constants.MissionCategory.Social,
		Difficulty = 3,
		Weight = 6,
		Duration = 30,
		RequiredAction = "FollowPlayer",
	},
	{
		Id = "group_dance",
		Name = "Dance Circle",
		Description = "Dance near 2 other players at the fountain.",
		Category = Constants.MissionCategory.Social,
		Difficulty = 3,
		Weight = 5,
		Duration = 15,
		TargetTag = Constants.Tags.Fountain,
		RequiredAction = "DanceNearPlayers",
		Target = 2,
	},
	{
		Id = "deliver_mail_npc",
		Name = "Special Delivery",
		Description = "Deliver mail to an NPC.",
		Category = Constants.MissionCategory.Social,
		Difficulty = 2,
		Weight = 7,
		RequiredAction = "DeliverToNPC",
	},

	-- ENVIRONMENTAL
	{
		Id = "touch_landmark",
		Name = "Landmark Hunter",
		Description = "Touch 3 different landmarks.",
		Category = Constants.MissionCategory.Environmental,
		Difficulty = 2,
		Weight = 8,
		TargetTag = Constants.Tags.Landmark,
		RequiredAction = "TouchMultiple",
		Target = 3,
	},
	{
		Id = "water_flowers",
		Name = "Green Thumb",
		Description = "Water flowers in the park.",
		Category = Constants.MissionCategory.Environmental,
		Difficulty = 1,
		Weight = 9,
		TargetDistrict = Constants.District.Park,
		RequiredAction = "InteractTagged",
		TargetTag = "FlowerBed",
	},
	{
		Id = "collect_litter",
		Name = "Clean Up",
		Description = "Collect 5 pieces of litter.",
		Category = Constants.MissionCategory.Environmental,
		Difficulty = 2,
		Weight = 7,
		RequiredAction = "CollectTagged",
		TargetTag = "Litter",
		Target = 5,
	},
	{
		Id = "visit_cafe",
		Name = "Coffee Run",
		Description = "Visit the café district.",
		Category = Constants.MissionCategory.Environmental,
		Difficulty = 1,
		Weight = 10,
		TargetDistrict = Constants.District.Cafe,
		RequiredAction = "EnterDistrict",
	},
	{
		Id = "visit_market",
		Name = "Market Day",
		Description = "Browse the market.",
		Category = Constants.MissionCategory.Environmental,
		Difficulty = 1,
		Weight = 10,
		TargetDistrict = Constants.District.Market,
		RequiredAction = "EnterDistrict",
	},

	-- TIMED
	{
		Id = "timed_plaza",
		Name = "Plaza Patrol",
		Description = "Stay in the plaza for 45 seconds during an active event.",
		Category = Constants.MissionCategory.Timed,
		Difficulty = 4,
		Weight = 4,
		Duration = 45,
		TargetDistrict = Constants.District.Plaza,
		RequiredAction = "StayInDistrictDuringEvent",
	},
	{
		Id = "timed_office",
		Name = "Overtime",
		Description = "Remain in the office for 30 seconds after a fire drill.",
		Category = Constants.MissionCategory.Timed,
		Difficulty = 4,
		Weight = 4,
		Duration = 30,
		TargetDistrict = Constants.District.Office,
		RequiredAction = "StayInDistrictAfterEvent",
		RequiredEvent = Constants.WorldEventType.FireDrill,
	},
	{
		Id = "timed_hide",
		Name = "Out of Sight",
		Description = "Stay out of CCTV view for 45 seconds.",
		Category = Constants.MissionCategory.Timed,
		Difficulty = 5,
		Weight = 3,
		Duration = 45,
		RequiredAction = "AvoidCCTV",
	},
}

return MissionConfig
