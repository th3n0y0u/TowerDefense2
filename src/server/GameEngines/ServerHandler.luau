local WaveEngine = require(game.ServerScriptService.GameEngines.EnemyHandler)
local TowerEngine = require(game.ServerScriptService.GameEngines.TowerHandler)
local Waves = require(script.Waves)
local DataManager = require(game.ServerScriptService.GameEngines.DataManager)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EventsFolder = ReplicatedStorage:WaitForChild("Events")

local CurrentWave = workspace.WorldValues:WaitForChild("CurrentWave")
local Map = workspace.CurrentMap:FindFirstChildWhichIsA("Folder")
local OnPlaceTower = EventsFolder:WaitForChild("OnPlaceTower")
local OnUpgradeTower = EventsFolder:WaitForChild("OnUpgradeTower")
local OnSellTower = EventsFolder:WaitForChild("OnSellTower")
local OnChangePriority = EventsFolder:WaitForChild("OnChangePriority")
local OnChangePosition = EventsFolder:WaitForChild("OnChangePosition")
local OnChangeMoney = EventsFolder:WaitForChild("OnChangeMoney")
local OnEndOfRound = EventsFolder:FindFirstChild("OnEndOfRound")

local currentlyPlayingAnimation = false
local checkdebounce = false

local function setCollisionGroup(player)
	player.CharacterAdded:Connect(function(character)
		for _, descendant in pairs(character:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CollisionGroup = "Players"
			end
		end
	end)
end

local function placeTower(player, name, cframe)
	TowerEngine.Spawn(player, name, cframe)
end

local function upgradeTower(player, object, path)
	TowerEngine.Upgrade(player, object, path)
end

local function sellTower(player, object)
	TowerEngine.Sell(player, object)
end

local function changePriority(player, object)
	TowerEngine.changePriority(player, object)
end

local function changePosition(player, object, position)
	TowerEngine.ChangePosition(player, object, position)
end

local function transferMoney(player, money, playerToTransfer)
	if player and playerToTransfer then
		if player.leaderstats.Cash.Value >= money then
			if playerToTransfer ~= player then
				player.leaderstats.Cash.Value -= money
				playerToTransfer.leaderstats.Cash.Value += money
			end
		end
	end
end

local function playSound(soundID)
	local Sound = Instance.new("Sound", game.Workspace.TemporaryItems)
	Sound.SoundId = soundID
	Sound.PlaybackSpeed = 1
	Sound.Volume = 1
	Sound:Play()
	coroutine.resume(coroutine.create(function()
		wait(Sound.TimeLength)
		Sound:Destroy()
	end) )
end

local function startGame()
	Map.StartofRoundSound:Play()
	
	while wait() do
		workspace.TemporaryItems:ClearAllChildren()
		
		if workspace.Enemies:GetChildren()[1] == nil then
			local Wave = Waves["Wave"..tostring(CurrentWave.Value)]
			for i, EnemySpawns in pairs(Wave) do
				WaveEngine.Spawn(EnemySpawns["Name"], EnemySpawns["Amount"], Map.MapParts.BeginPart) 
			end
			
			if CurrentWave.Value == 40 then
				if workspace.Enemies:FindFirstChild("The Necrofiend") then
					while wait() do
						if workspace.Enemies:FindFirstChild("The Necrofiend").Humanoid.Health <= 10000 then
							Map.EndofRoundSound:Play()
							
							repeat wait() until workspace.Enemies:FindFirstChild("The Necrofiend").Humanoid.Health <= 0 
							for _, v in pairs(game.Players:GetChildren()) do 
								v.Character.HumanoidRootPart.Anchored = true 
							end
							OnEndOfRound:FireAllClients("Won") 
							break
						end
					end
				end
			end
			
			repeat wait() until workspace.Enemies:GetChildren()[1] == nil
			
			for _, player in pairs(game.Players:GetPlayers()) do
				player.leaderstats.Cash.Value += 50 + (25 * CurrentWave.Value) 
			end
			
			wait(5)
			CurrentWave.Value += 1
		end
	end
end

local function playerRemoving(player)
	for _, tower in pairs(game.Workspace.Towers:GetChildren()) do
		if tower.TowerValues.Owner.Value == player then
			tower:Destroy()
		end
	end
end

local function checkHealth()
	if checkdebounce == false then
		if Map.MapParts.EndPart.HP.Value <= 0 then
			checkdebounce = true
			OnEndOfRound:FireAllClients("Lost")
			for _, v in pairs(game.Players:GetChildren()) do 
				if v:IsA("Player") then
					v.Character.HumanoidRootPart.Anchored = true 
				end
			end 
		end 
	end
end

game.Lighting.Ambient = Map.Lightning.Ambient.Value
game.Lighting.Brightness = Map.Lightning.Brightness.Value
game.Lighting.ColorShift_Bottom = Map.Lightning.ColorShift_Bottom.Value
game.Lighting.ColorShift_Top = Map.Lightning.ColorShift_Top.Value
game.Lighting.OutdoorAmbient = Map.Lightning.OutdoorAmbient.Value
game.Lighting.ShadowSoftness = Map.Lightning.ShadowSoftness.Value
game.Lighting.TimeOfDay = Map.Lightning.TimeOfDay.Value
game.Lighting.FogColor = Map.Lightning.FogColor.Value
game.Lighting.FogEnd = Map.Lightning.FogEnd.Value

Map.MapParts.EndPart.HP:GetPropertyChangedSignal("Value"):Connect(checkHealth)
game.Players.PlayerAdded:Connect(setCollisionGroup) 
game.Players.PlayerRemoving:Connect(playerRemoving)
OnChangeMoney.OnServerEvent:Connect(transferMoney)
OnChangePriority.OnServerEvent:Connect(changePriority)
OnChangePosition.OnServerEvent:Connect(changePosition)
OnPlaceTower.OnServerEvent:Connect(placeTower)
OnUpgradeTower.OnServerEvent:Connect(upgradeTower)
OnSellTower.OnServerEvent:Connect(sellTower)

repeat wait(1) workspace.WorldValues.TimeRemainingUntil.Value -= 1 playSound("rbxassetid://9126031156") until workspace.WorldValues.TimeRemainingUntil.Value <= 0
startGame()