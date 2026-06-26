--[[
	Side activity definitions — harmless decoy tasks for all players.
	These award small coin rewards and help Agents blend in.
]]

local Constants = require(script.Parent.Parent.Constants)

local SideActivityConfig = {}

SideActivityConfig.Definitions = {
	{
		Id = "vending_snack",
		Name = "Grab a Snack",
		Description = "Use a vending machine.",
		CoinReward = 5,
		TargetTag = Constants.Tags.VendingMachine,
		Cooldown = 45,
	},
	{
		Id = "feed_ducks",
		Name = "Feed the Ducks",
		Description = "Feed ducks at the park pond.",
		CoinReward = 5,
		TargetTag = "DuckFeeding",
		Cooldown = 60,
	},
	{
		Id = "collect_litter",
		Name = "Community Cleanup",
		Description = "Pick up litter.",
		CoinReward = 8,
		TargetTag = "Litter",
		Cooldown = 30,
	},
	{
		Id = "water_flowers",
		Name = "Water Flowers",
		Description = "Water flowers in the park.",
		CoinReward = 5,
		TargetTag = "FlowerBed",
		Cooldown = 45,
	},
	{
		Id = "take_photo",
		Name = "Tourist Photo",
		Description = "Take a photo at a landmark.",
		CoinReward = 6,
		TargetTag = Constants.Tags.Landmark,
		Cooldown = 60,
	},
	{
		Id = "recycle_bottle",
		Name = "Recycle",
		Description = "Recycle a bottle.",
		CoinReward = 4,
		TargetTag = "RecycleBin",
		Cooldown = 30,
	},
	{
		Id = "dance_fountain",
		Name = "Fountain Dance",
		Description = "Dance near a fountain.",
		CoinReward = 7,
		TargetTag = Constants.Tags.Fountain,
		Cooldown = 45,
	},
	{
		Id = "deliver_mail",
		Name = "Mail Delivery",
		Description = "Deliver mail to a mailbox.",
		CoinReward = 8,
		TargetTag = "Mailbox",
		Cooldown = 60,
	},
	{
		Id = "visit_landmark",
		Name = "Sightseeing",
		Description = "Visit a landmark.",
		CoinReward = 5,
		TargetTag = Constants.Tags.Landmark,
		Cooldown = 30,
	},
}

--- Returns all side activity definitions.
--- @return table
function SideActivityConfig.getAll()
	return SideActivityConfig.Definitions
end

--- Returns a side activity by id.
--- @param id string
--- @return table?
function SideActivityConfig.getById(id: string)
	for _, activity in SideActivityConfig.Definitions do
		if activity.Id == id then
			return activity
		end
	end
	return nil
end

return SideActivityConfig
