local ProfileService = require(script.ProfileService)
local Players = game:GetService("Players")
local Profiles = {}
local DataManager = {}
local ProfileStore = ProfileService.GetProfileStore(
	"Player",
	{
		Money = 0;
		Wins = 0;
		Slot1 = "Baller";
		Slot2 = "Bomber";
		Slot3 = "Paintballer";
		Slot4 = "Rocketeer";
		Slot5 = "Fencer";
		Slot6 = "Slingshotter"; 
	}
)

local function onPlayerAdded(player)
	local profile = ProfileStore:LoadProfileAsync(
		"Player_" .. player.UserId,
		"ForceLoad"
	)
	
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	
	local TowerSlots = Instance.new("Folder")
	TowerSlots.Name = "TowerSlots"
	TowerSlots.Parent = player
	
	local Cash = Instance.new("IntValue")
	Cash.Value = 10000
	Cash.Name = "Cash"
	Cash.Parent = leaderstats
	
	local Slot1 = Instance.new("StringValue")
	Slot1.Name = "Slot1"
	Slot1.Parent = TowerSlots
	
	local Slot2 = Instance.new("StringValue")
	Slot2.Name = "Slot2"
	Slot2.Parent = TowerSlots
	
	local Slot3 = Instance.new("StringValue")
	Slot3.Name = "Slot3"
	Slot3.Parent = TowerSlots
	
	local Slot4 = Instance.new("StringValue")
	Slot4.Name = "Slot4"
	Slot4.Parent = TowerSlots
	
	local Slot5 = Instance.new("StringValue")
	Slot5.Name = "Slot5"
	Slot5.Parent = TowerSlots
	
	local Slot6 = Instance.new("StringValue")
	Slot6.Name = "Slot6"
	Slot6.Parent = TowerSlots
	
	local TowerCount = Instance.new("IntValue")
	TowerCount.Name = "TowerCount"
	TowerCount.Parent = TowerSlots
	
	if profile then
		profile:ListenToRelease(function()
			Profiles[player] = nil
			player:Kick()
		end)
		
		if player:IsDescendantOf(Players) then
			Profiles[player] = profile
			
			Slot1.Value = profile.Data.Slot1
			Slot2.Value = profile.Data.Slot2
			Slot3.Value = profile.Data.Slot3
			Slot4.Value = profile.Data.Slot4
			Slot5.Value = profile.Data.Slot5
			Slot6.Value = profile.Data.Slot6
		else
			profile:Release()
		end
	else
		player:Kick()
	end
end

local function onPlayerRemoving(player)
	local profile = Profiles[player]
	if profile then
		profile.Data.Slot1 = player.TowerSlots.Slot1.Value
		profile.Data.Slot2 = player.TowerSlots.Slot2.Value
		profile.Data.Slot3 = player.TowerSlots.Slot3.Value
		profile.Data.Slot4 = player.TowerSlots.Slot4.Value
		profile.Data.Slot5 = player.TowerSlots.Slot5.Value
		profile.Data.Slot6 = player.TowerSlots.Slot6.Value
		profile:Release()
	end
end

Players.PlayerRemoving:Connect(onPlayerRemoving)
Players.PlayerAdded:Connect(onPlayerAdded)

function DataManager:Get(player)
	local profile = Profiles[player]
	
	if profile then
		return profile.Data
	end
end

return DataManager
