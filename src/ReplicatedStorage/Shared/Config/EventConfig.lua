--[[
	World event definitions — dynamic events that alter map behavior every 60–90 seconds.
]]

local Constants = require(script.Parent.Parent.Constants)

local EventConfig = {}

EventConfig.Definitions = {
	{
		Id = Constants.WorldEventType.Rain,
		Name = "Sudden Rain",
		Description = "Rain begins! Players seek shelter.",
		Duration = 45,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			MovementSpeedMultiplier = 0.9,
			SeekShelter = true,
		},
	},
	{
		Id = Constants.WorldEventType.PowerOutage,
		Name = "Power Outage",
		Description = "Lights flicker out across the city.",
		Duration = 30,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			DisableCCTV = true,
			LightingDim = 0.3,
		},
	},
	{
		Id = Constants.WorldEventType.Festival,
		Name = "Street Festival",
		Description = "A festival draws crowds to the plaza.",
		Duration = 60,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			CrowdDistrict = Constants.District.Plaza,
			NPCCount = 8,
		},
	},
	{
		Id = Constants.WorldEventType.FireDrill,
		Name = "Fire Drill",
		Description = "Everyone must evacuate buildings!",
		Duration = 40,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			EvacuateDistricts = { Constants.District.Office, Constants.District.Apartment },
		},
	},
	{
		Id = Constants.WorldEventType.NPCParade,
		Name = "NPC Parade",
		Description = "A parade marches through the market.",
		Duration = 50,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			ParadeRoute = Constants.District.Market,
			BlockMovement = true,
		},
	},
	{
		Id = Constants.WorldEventType.TrainArrival,
		Name = "Train Arrival",
		Description = "A train arrives at the station — crowds gather.",
		Duration = 35,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			CrowdDistrict = Constants.District.Bridge,
		},
	},
	{
		Id = Constants.WorldEventType.PoliceInspection,
		Name = "Police Inspection",
		Description = "Police inspect the area — suspicion rises faster.",
		Duration = 45,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			SuspicionMultiplier = 2.0,
			InspectionDistrict = Constants.District.Plaza,
		},
	},
	{
		Id = Constants.WorldEventType.RoadClosure,
		Name = "Road Closure",
		Description = "A road is temporarily closed.",
		Duration = 40,
		MinInterval = 60,
		MaxInterval = 90,
		Effects = {
			ClosedDistricts = { Constants.District.Bridge },
		},
	},
}

--- Returns all world event definitions.
--- @return table
function EventConfig.getAll()
	return EventConfig.Definitions
end

--- Returns an event definition by id.
--- @param id string
--- @return table?
function EventConfig.getById(id: string)
	for _, event in EventConfig.Definitions do
		if event.Id == id then
			return event
		end
	end
	return nil
end

return EventConfig
