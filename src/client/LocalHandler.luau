local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(0.05, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)
local EnemiesFolder = workspace:WaitForChild("Enemies")
local TowersFolder = ReplicatedStorage:WaitForChild("Towers")
local PlaceHolderFolder = workspace:WaitForChild("PlaceholderTowers")
local EventsFolder = ReplicatedStorage:WaitForChild("Events")

local OnPlaceTower = EventsFolder:WaitForChild("OnPlaceTower")
local OnSellTower = EventsFolder:WaitForChild("OnSellTower")
local OnUpgradeTower = EventsFolder:WaitForChild("OnUpgradeTower")
local OnChangePriority = EventsFolder:WaitForChild("OnChangePriority")
local OnEndOfRound = EventsFolder:WaitForChild("OnEndOfRound")
local OnChangeMoney = EventsFolder:WaitForChild("OnChangeMoney")
local OnSendBackInfo = EventsFolder:WaitForChild("OnSendBackInfo")
local OnChangePosition = EventsFolder:WaitForChild("OnChangePosition")

local GameMenuGUI = player.PlayerGui:WaitForChild("GameMenu")
local UpgradeFrame = GameMenuGUI:WaitForChild("UpgradeFrame")
local CurrentWave = workspace.WorldValues:WaitForChild("CurrentWave")
local CurrentMap = workspace.CurrentMap:FindFirstChildWhichIsA("Folder")

local towerToPlace = nil
local placeholderTowerAnimation = nil
local towerUpgradingQueue = nil
local currentlyUsingRay
local currentlyUpgrading
local currentlyUpgrading2
local currentlySelling
local currentlyChoosingPosition
local canPlace = false
local canSelectPosition = false
local canSetPosition = false
local currentDebounce = false
local currentDebounce2 = false
local transferMoneyMenuOpen = false
local playerListOpen = false
local rotationAngle = 0

function tween(part1, part2)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = part1.CFrame

	local tween = TweenService:Create(camera, tweenInfo4, {CFrame = part2.CFrame})
	tween:Play()

	wait(15)

	camera.CameraType = Enum.CameraType.Custom
end

local function changeAmountOfWaves()
	GameMenuGUI.HealthBackgroundBar.WaveAmount.Text = workspace.WorldValues.TotalWaves.Value - workspace.WorldValues.CurrentWave.Value.." Waves Remaining" 
end

local function changeHealth()
	GameMenuGUI.HealthBackgroundBar.Health.Text = CurrentMap.MapParts.EndPart.HP.Value.."/".."100"
	GameMenuGUI.HealthBackgroundBar.HealthBar:TweenSize(UDim2.new(CurrentMap.MapParts.EndPart.HP.Value / 100, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine)
	
	if CurrentMap.MapParts.EndPart.HP.Value <= 66 then
		GameMenuGUI.HealthBackgroundBar.BackgroundColor3 = Color3.new(0.513725, 0.513725, 0)
	elseif CurrentMap.MapParts.EndPart.HP.Value <= 33 then
		GameMenuGUI.HealthBackgroundBar.BackgroundColor3 = Color3.new(0.333333, 0, 0)
	end
end

local function changeStats() 
	GameMenuGUI.TowerCount.Text = player:WaitForChild("TowerSlots").TowerCount.Value.."/"..48 
	GameMenuGUI.Money.Text = player.leaderstats.Cash.Value.."$"
end

local function openclosetransferMoney()
	if transferMoneyMenuOpen == false then
		transferMoneyMenuOpen = true
		GameMenuGUI.TransferMoney.OpenButton.Text = "Close ↓"
		GameMenuGUI.TransferMoney:TweenPosition(UDim2.new(0.137, 0, 0.724, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.3) 
	elseif transferMoneyMenuOpen == true then
		transferMoneyMenuOpen = false
		GameMenuGUI.TransferMoney.OpenButton.Text = "Transfer Money ↑"
		GameMenuGUI.TransferMoney:TweenPosition(UDim2.new(0.137, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.3) 
	end
end

local function errorMessage(text)
	local newErrorMessage = script.ErrorMessageTemplate:Clone()
	newErrorMessage.Parent = GameMenuGUI.ErrorMessages 
	newErrorMessage.Text = text
	newErrorMessage:TweenPosition(UDim2.new(-0.302, 0, -1.914, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 1)

	for i = 0.1, 1, 0.1 do
		newErrorMessage.TextTransparency = i
		wait(0.1)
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

local function roundDecimal(num, places)
	places = math.pow(10, places or 0)
	num = num * places

	if num >= 0 then 
		num = math.floor(num + 0.5) 
	else 
		num = math.ceil(num - 0.5) 
	end

	return num / places 
end
 
local function openPlayerList()
	if playerListOpen == false then
		playerListOpen = true
		GameMenuGUI.TransferMoney.PlayerList.Visible = true
		GameMenuGUI.TransferMoney.PlayerList:TweenSizeAndPosition(UDim2.new(0.498, 0, 1.061, 0), UDim2.new(0.178, 0, 0.359, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.3)
		GameMenuGUI.TransferMoney.OpenPlayersButton.Text = "↓"
		
		for i, v in pairs(game.Players:GetPlayers()) do
			if v.Name ~= game.Players.LocalPlayer.Name then
				local userId = v.UserId
				local thumbType = Enum.ThumbnailType.HeadShot
				local thumbSize = Enum.ThumbnailSize.Size420x420
				local content, isReady = game.Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)
				local newTemplate = script.PlayerListTemplate:Clone()
				newTemplate.PlayerName.Text = v.Name
				newTemplate.PlayerImage.Image = content
				newTemplate.Parent = GameMenuGUI.TransferMoney.PlayerList
				newTemplate.Position = UDim2.new(0, 0, (0.12 * (i - 2)), 0)
				
				newTemplate.MouseButton1Up:Connect(function()
					GameMenuGUI.TransferMoney.PlayerName.Text = v.Name
					GameMenuGUI.TransferMoney.PlayerImage.Image = content
					
					playerListOpen = false
					GameMenuGUI.TransferMoney.OpenPlayersButton.Text = "↑"
					GameMenuGUI.TransferMoney.PlayerList:TweenSizeAndPosition(UDim2.new(0.498, 00.157, 0), UDim2.new(0.178, 0, 0.359, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.3)
					GameMenuGUI.TransferMoney.PlayerList:ClearAllChildren()
					GameMenuGUI.TransferMoney.PlayerList.Visible = false
				end)
			end
		end
	elseif playerListOpen == true then
		playerListOpen = false
		GameMenuGUI.TransferMoney.OpenPlayersButton.Text = "↑"
		GameMenuGUI.TransferMoney.PlayerList:TweenSizeAndPosition(UDim2.new(0.498, 00.157, 0), UDim2.new(0.178, 0, 0.359, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.3)
		GameMenuGUI.TransferMoney.PlayerList:ClearAllChildren()
		GameMenuGUI.TransferMoney.PlayerList.Visible = false
	end
end

local function transferMoney()
	local function transferMoneyErrorMessage(text)
		GameMenuGUI.TransferMoney.MoneyAmount.Text = text
		wait(0.5)
		GameMenuGUI.TransferMoney.MoneyAmount.Text = "Money Amount"
	end
	
	if tonumber(GameMenuGUI.TransferMoney.MoneyAmount.Text) and tonumber(GameMenuGUI.TransferMoney.MoneyAmount.Text) > 0 then
		if tonumber(GameMenuGUI.TransferMoney.MoneyAmount.Text) <= player.leaderstats.Cash.Value then
			if game.Players:FindFirstChild(GameMenuGUI.TransferMoney.PlayerName.Text) and GameMenuGUI.TransferMoney.PlayerName.Text ~= game.Players.LocalPlayer.Name then
				OnChangeMoney:FireServer(tonumber(GameMenuGUI.TransferMoney.MoneyAmount.Text), game.Players:FindFirstChild(GameMenuGUI.TransferMoney.PlayerName.Text)) 
				--playSound("rbxassetid://13865734018") 
				GameMenuGUI.TransferMoney.MoneyAmount.Text = "Money Amount" 
			else
				transferMoneyErrorMessage("Invalid player!")
			end
		else
			transferMoneyErrorMessage("Not enough money!")
		end
	else
		transferMoneyErrorMessage("Invalid number!")
	end
end

local function startingGame()
	changeHealth()
	GameMenuGUI.WaveStarting.Visible = false
end 

local function castRay()
	local mousePosition = UserInputService:GetMouseLocation()
	local mouseRay = camera:ViewportPointToRay(mousePosition.X, mousePosition.Y)

	local raycastResult = workspace:Raycast(mouseRay.Origin, mouseRay.Direction * 1000)

	return raycastResult
end

local function setGUIInfo()
	if #PlaceHolderFolder:GetChildren() == 0 then
		local raycastResult = castRay()
		if raycastResult and raycastResult.Instance then
			if raycastResult.Instance.Parent:FindFirstChild("Humanoid") then
				if raycastResult.Instance.Parent:IsDescendantOf(EnemiesFolder) then
					GameMenuGUI.EnemyInfo.EnemyName.Text = raycastResult.Instance.Parent.Name
					GameMenuGUI.EnemyInfo.BackgroundBar.AmountOfHealth.Text = math.floor(raycastResult.Instance.Parent.Humanoid.Health + 0.5).."/"..raycastResult.Instance.Parent.Humanoid.MaxHealth
					GameMenuGUI.EnemyInfo.BackgroundBar.HealthBar:TweenSize(UDim2.new(raycastResult.Instance.Parent.Humanoid.Health / raycastResult.Instance.Parent.Humanoid.MaxHealth, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine)
					GameMenuGUI.EnemyInfo.Position = UDim2.new(0, mouse.X, 0, mouse.Y)
					GameMenuGUI.EnemyInfo.Visible = true
					GameMenuGUI.TowerInfo.Visible = false
				elseif raycastResult.Instance.Parent:IsDescendantOf(workspace.Towers) then
					if raycastResult.Instance.Name ~= "RangePart" then
						GameMenuGUI.TowerInfo.TowerName.Text = raycastResult.Instance.Parent.TowerValues.Owner.Value.Name.."'s "..raycastResult.Instance.Parent.Name
						GameMenuGUI.TowerInfo.Position = UDim2.new(0, mouse.X, 0, mouse.Y)
						GameMenuGUI.TowerInfo.Visible = true
						GameMenuGUI.EnemyInfo.Visible = false
					end
				else
					GameMenuGUI.EnemyInfo.Visible = false
					GameMenuGUI.TowerInfo.Visible = false 
				end
			elseif raycastResult.Instance:IsDescendantOf(workspace.Traps) then
				GameMenuGUI.EnemyInfo.EnemyName.Text = raycastResult.Instance.Name
				GameMenuGUI.EnemyInfo.BackgroundBar.AmountOfHealth.Text = math.floor(raycastResult.Instance.HP.Value + 0.5).."/"..raycastResult.Instance.MaxHP.Value
				GameMenuGUI.EnemyInfo.BackgroundBar.HealthBar:TweenSize(UDim2.new(raycastResult.Instance.HP.Value / raycastResult.Instance.MaxHP.Value, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Sine)
				GameMenuGUI.EnemyInfo.Position = UDim2.new(0, mouse.X, 0, mouse.Y)
				GameMenuGUI.EnemyInfo.Visible = true
				GameMenuGUI.TowerInfo.Visible = false
			else
				GameMenuGUI.EnemyInfo.Visible = false
				GameMenuGUI.TowerInfo.Visible = false
			end
		else
			GameMenuGUI.EnemyInfo.Visible = false
			GameMenuGUI.TowerInfo.Visible = false 
		end
	end
end

local function movePlaceHolderTower(PlaceHolderTower)
	if PlaceHolderFolder:FindFirstChild(PlaceHolderTower.Name) then
		local mousePosition = UserInputService:GetMouseLocation()
		local mouseRay = camera:ViewportPointToRay(mousePosition.X, mousePosition.Y)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = {CurrentMap.PlaceableAreas:GetChildren(), CurrentMap.Paths:GetChildren(), CurrentMap.MapParts:GetChildren(), workspace.Towers:GetChildren()}

		local raycastResult = workspace:Raycast(mouseRay.Origin, mouseRay.Direction * 1000, raycastParams)

		if raycastResult and raycastResult.Instance then
			if PlaceHolderTower and PlaceHolderTower.PrimaryPart then
				canPlace = true
				local x = raycastResult.Position.X
				local y = raycastResult.Position.Y + PlaceHolderTower["Torso"].Size.Y + (PlaceHolderTower.PrimaryPart.Size.Y / 2) + PlaceHolderTower.RangePart.Size.X
				local z = raycastResult.Position.Z
				local newCFrame = CFrame.new(x, y, z)
				local goal = {CFrame = newCFrame * CFrame.Angles(0, math.rad(rotationAngle), 0)}
				local Tween = TweenService:Create(PlaceHolderTower.HumanoidRootPart, tweenInfo3, goal)
				Tween:Play()
				GameMenuGUI.Instructions:TweenPosition(UDim2.new(0, mousePosition.X, 0, mousePosition.Y - 10), Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.05)
				
				PlaceHolderTower:FindFirstChild("RangePart").BrickColor = BrickColor.new("Really blue")
				
				if not (raycastResult.Instance:IsDescendantOf(CurrentMap.PlaceableAreas)) and (raycastResult.Instance.Name ~= "RangePart") then 
					canPlace = false
				elseif (raycastResult.Instance:IsDescendantOf(CurrentMap.MapParts)) then
					canPlace = false
				end
				
				
			end
		else
			canPlace = false
		end
		
		if canPlace == false then
			PlaceHolderTower:FindFirstChild("RangePart").BrickColor = BrickColor.new("Really red")
		end
	end
end

local function setUpRestrictedAreas()
	for _, part in pairs(CurrentMap.RestrictedAreas:GetChildren()) do
		part.Transparency = 0.5
	end

	for _, tower in pairs(workspace.Towers:GetChildren()) do 
		for _, part in pairs(tower:GetChildren()) do
			if part.Name == "RestrictedArea" then
				part.Transparency = 0.5
			end
		end
	end
end

local function removeRestrictedAreas()
	for _, part in pairs(CurrentMap.RestrictedAreas:GetChildren()) do
		part.Transparency = 1
	end

	for _, tower in pairs(workspace.Towers:GetChildren()) do 
		for _, part in pairs(tower:GetChildren()) do
			if part.Name == "RestrictedArea" then
				part.Transparency = 1
			end
		end
	end
end

local function setUpPlaceHolderTower()
	PlaceHolderFolder:ClearAllChildren()
	local PlaceHolderTower = towerToPlace:Clone()
	PlaceHolderTower.NPCTargettingScript.Disabled = true
	PlaceHolderTower.Parent = workspace.PlaceholderTowers 
	PlaceHolderTower.RangePart.Transparency = 0.5
	PlaceHolderTower.RestrictedArea.Transparency = 1
	GameMenuGUI.Instructions.Visible = true

	placeholderTowerAnimation = PlaceHolderTower:WaitForChild("Humanoid"):WaitForChild("Animator"):LoadAnimation(PlaceHolderTower.TowerAnimations.IdleAnimation)
	placeholderTowerAnimation.Priority = Enum.AnimationPriority.Idle
	placeholderTowerAnimation:Play()
	
	for _, tower in pairs(workspace.Towers:GetChildren()) do
		tower.RangePart.Transparency = 1
	end
	
	local goal = {Size = Vector3.new(0.001, PlaceHolderTower.TowerValues.Range.Value, PlaceHolderTower.TowerValues.Range.Value)}
	local tween = TweenService:Create(PlaceHolderTower.RangePart, tweenInfo, goal)
	PlaceHolderTower.RangePart.Transparency = 0.5
	tween:Play()
	
	setUpRestrictedAreas()
	
	currentlyUsingRay = RunService.RenderStepped:Connect(function()
		movePlaceHolderTower(PlaceHolderTower)
	end) 
end

local function setUpSlots()
	repeat wait() until player:FindFirstChild("TowerSlots")
	
	local userId = game.Players.LocalPlayer.UserId
	local thumbType = Enum.ThumbnailType.HeadShot
	local thumbSize = Enum.ThumbnailSize.Size420x420
	local content, isReady = game.Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)
	GameMenuGUI.TransferMoney.PlayerName.Text = game.Players.LocalPlayer.Name
	GameMenuGUI.TransferMoney.PlayerImage.Image = content
	GameMenuGUI.HealthBackgroundBar:FindFirstChild("Health").Text = CurrentMap.MapParts.EndPart.HP.Value.."/".."100"
	if TowersFolder:FindFirstChild(player.TowerSlots.Slot1.Value) then
		GameMenuGUI.Slots.Slot1.Price.Text = TowersFolder:FindFirstChild(player.TowerSlots.Slot1.Value).TowerValues.Price.Value.."$"
	end
	if TowersFolder:FindFirstChild(player.TowerSlots.Slot2.Value) then
		GameMenuGUI.Slots.Slot2.Price.Text = TowersFolder:FindFirstChild(player.TowerSlots.Slot2.Value).TowerValues.Price.Value.."$"
	end
	if TowersFolder:FindFirstChild(player.TowerSlots.Slot3.Value) then
		GameMenuGUI.Slots.Slot3.Price.Text = TowersFolder:FindFirstChild(player.TowerSlots.Slot3.Value).TowerValues.Price.Value.."$"
	end
	if TowersFolder:FindFirstChild(player.TowerSlots.Slot4.Value) then
		GameMenuGUI.Slots.Slot4.Price.Text = TowersFolder:FindFirstChild(player.TowerSlots.Slot4.Value).TowerValues.Price.Value.."$" 
	end
	if TowersFolder:FindFirstChild(player.TowerSlots.Slot5.Value) then
		GameMenuGUI.Slots.Slot5.Price.Text = TowersFolder:FindFirstChild(player.TowerSlots.Slot5.Value).TowerValues.Price.Value.."$"
	end
	
	for _, button in pairs(GameMenuGUI.Slots:GetChildren()) do
		local ViewPortFrame = ReplicatedStorage.Images:FindFirstChild(player.TowerSlots[button.Name].Value)
		
		if ViewPortFrame then
			local newViewPortFrame = ViewPortFrame:Clone()
			newViewPortFrame.Parent = button
			local newAnimation = newViewPortFrame.WorldModel:FindFirstChildOfClass("Model").Humanoid:LoadAnimation(newViewPortFrame.WorldModel:FindFirstChildOfClass("Model").TowerAnimations.IdleAnimation)
			newAnimation:Play()
		end
	end
end

local function placeTower()
	if canPlace == true then
		if #PlaceHolderFolder:GetChildren() >= 1 then
			if player.leaderstats.Cash.Value >= towerToPlace.TowerValues.Price.Value then
				if player.TowerSlots.TowerCount.Value < 36 then
					local PlaceHolderTower = PlaceHolderFolder:FindFirstChildWhichIsA("Model")
					OnPlaceTower:FireServer(PlaceHolderTower.Name, CFrame.new(PlaceHolderTower.HumanoidRootPart.Position) * CFrame.Angles(0, math.rad(rotationAngle), 0))
					PlaceHolderTower:Destroy()
					towerToPlace = nil
					canPlace = false
					GameMenuGUI.Instructions.Visible = false
					removeRestrictedAreas()
					--playSound("rbxassetid://13865734018") 
				end
			else
				errorMessage("You cannot afford this!")
			end
		end
	else
		if #PlaceHolderFolder:GetChildren() >= 1 then
			errorMessage("You cannot place that there!")
		end
	end
end

local function rotateTower()
	local PlaceHolderTower = PlaceHolderFolder:FindFirstChildWhichIsA("Model")
	if PlaceHolderTower then
		if rotationAngle > 360 then
			rotationAngle = 0
		end

		rotationAngle += 45
	end
end

local function deleteTower()
	if towerUpgradingQueue then
		UpgradeFrame.Visible = false
		
		if towerUpgradingQueue:FindFirstChild("RangePart") then
			towerUpgradingQueue.RangePart.Transparency = 1 
			towerUpgradingQueue.RangePart.Size = Vector3.new(0.001, 0.5, 0.5)
		end
		
		towerUpgradingQueue = nil
	end
	
	GameMenuGUI.Instructions.Visible = false
	towerToPlace = nil
	PlaceHolderFolder:ClearAllChildren() 
	removeRestrictedAreas()
end

local function changePosition()
	if canSelectPosition == true then
		local SelectedPosition = game.Workspace.PlaceholderTowers:FindFirstChild("SetPosition")
		towerUpgradingQueue.RangePart.Transparency = 1
		OnChangePosition:FireServer(towerUpgradingQueue, SelectedPosition.CFrame)
		canSelectPosition = false
		SelectedPosition:Destroy()
		deleteTower()
	end
	
	currentlyChoosingPosition:Disconnect() 
	currentlyUsingRay:Disconnect()
end

local function upgradeGUI()
	if #PlaceHolderFolder:GetChildren() == 0 then
		local raycastResult = castRay()
		if raycastResult and raycastResult.Instance then
			if (raycastResult.Instance.Parent:IsDescendantOf(workspace.Towers)) and (raycastResult.Instance.Name ~= "RangePart") then
				if raycastResult.Instance.Parent:FindFirstChild("TowerValues") then
					if raycastResult.Instance.Parent.TowerValues.Owner.Value == player then
						
						if towerUpgradingQueue then
							if towerUpgradingQueue:FindFirstChild("RangePart") then
								towerUpgradingQueue.RangePart.Size = Vector3.new(0.001, 0.5, 0.5)
							end
						end
						
						for _, towers in pairs(workspace.Towers:GetChildren()) do
							towers.RangePart.Transparency = 1
						end

						if currentlySelling then
							currentlySelling:Disconnect()
						end

						if currentlyUpgrading or currentlyUpgrading2 then
							currentlyUpgrading:Disconnect()
							currentlyUpgrading2:Disconnect()
						end
						
						if currentlyChoosingPosition then
							currentlyChoosingPosition:Disconnect()
						end

						UpgradeFrame.Visible = true
						towerUpgradingQueue = raycastResult.Instance.Parent 
						UpgradeFrame.TowerName.Text = towerUpgradingQueue.Name
						UpgradeFrame.ImageFrame:ClearAllChildren()
						
						for i, v in pairs(UpgradeFrame.UpgradePath1:GetChildren()) do
							if (v.Name == "1") or (v.Name == "2") or (v.Name == "3") or (v.Name == "4") or (v.Name == "5") then
								v.BackgroundColor3 = Color3.new(0.243137, 0.243137, 0.243137)
							end
						end
						
						for i, v in pairs(UpgradeFrame.UpgradePath2:GetChildren()) do
							if (v.Name == "1") or (v.Name == "2") or (v.Name == "3") or (v.Name == "4") or (v.Name == "5") then
								v.BackgroundColor3 = Color3.new(0.243137, 0.243137, 0.243137)
							end
						end
						
						local newViewPortFrame = ReplicatedStorage.Images:FindFirstChild(towerUpgradingQueue.Name):Clone()
						newViewPortFrame.Parent = UpgradeFrame.ImageFrame 
						local newAnimation = newViewPortFrame.WorldModel:FindFirstChildOfClass("Model").Humanoid:LoadAnimation(newViewPortFrame.WorldModel:FindFirstChildOfClass("Model").TowerAnimations.IdleAnimation)
						newAnimation:Play()

						local function updateText() 
							if (UpgradeFrame.Visible == true) and (towerUpgradingQueue) and (towerUpgradingQueue:FindFirstChild("RangePart")) then
								local UpgradePath1Folder = ReplicatedStorage.TowerUpgrades:FindFirstChild(towerUpgradingQueue.Name):FindFirstChild("UpgradePath")
								local UpgradePath2Folder = ReplicatedStorage.TowerUpgrades:FindFirstChild(towerUpgradingQueue.Name):FindFirstChild("UpgradePath2") 
								local goal = {Size = Vector3.new(0.001, towerUpgradingQueue.TowerValues.Range.Value, towerUpgradingQueue.TowerValues.Range.Value)}
								local tween = TweenService:Create(towerUpgradingQueue.RangePart, tweenInfo, goal)
								
								if towerUpgradingQueue:FindFirstChild("SetPosition") then
									if workspace.PlaceholderTowers:FindFirstChild("SetPosition") == nil then
										canSetPosition = false
										local newPosition = towerUpgradingQueue.SetPosition:Clone()
										newPosition.Transparency = 0.5
										newPosition.CFrame = towerUpgradingQueue.TowerValues.CFrameToShootAt.Value
										newPosition.Parent = workspace.PlaceholderTowers
									end
								else
									towerUpgradingQueue.RangePart.Transparency = 0.5 
								end
								
								tween:Play()
								UpgradeFrame.TotalDamage.Text = "Total Damage: "..towerUpgradingQueue.TowerValues.TotalDamage.Value
								UpgradeFrame.SellButton.Text = "Sell Tower: "..math.floor(towerUpgradingQueue.TowerValues.Price.Value / 3 + 0.5).."$"
								UpgradeFrame.ChangePriority.Text = "Priority: "..towerUpgradingQueue.TowerValues.CurrentPriority.Value
								
								local function updateUpgradeText()
									UpgradeFrame.UpgradePath1.UpgradeButton.Text = "Upgrade Tower: "..UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue.Value + 1)).Price.Value.."$"
									UpgradeFrame.UpgradeStats1.Range.Text = "Range: "..towerUpgradingQueue.TowerValues.Range.Value.." --> "..UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue.Value + 1)).Range.Value
									UpgradeFrame.UpgradeStats1.SPA.Text = "SPA: "..towerUpgradingQueue.TowerValues.SPA.Value.." --> "..UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue.Value + 1)).SPA.Value  + towerUpgradingQueue.TowerValues.ReloadTime.Value
									UpgradeFrame.UpgradeStats1.Damage.Text = "Range: "..towerUpgradingQueue.TowerValues.Damage.Value.." --> "..UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue.Value + 1)).Damage.Value
									UpgradeFrame.UpgradePath1.UpgradeName.Text = UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue.Value + 1)):FindFirstChild("Name").Value
								end
								
								local function updateUpgradeText2()
									UpgradeFrame.UpgradePath2.UpgradeButton.Text = "Upgrade Tower: "..UpgradePath2Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue2.Value + 1)).Price.Value.."$"
									UpgradeFrame.UpgradeStats2.Range.Text = "Range: "..towerUpgradingQueue.TowerValues.Range.Value.." --> "..UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue2.Value + 1)).Range.Value
									UpgradeFrame.UpgradeStats2.SPA.Text = "SPA: "..towerUpgradingQueue.TowerValues.SPA.Value.." --> "..UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue2.Value + 1)).SPA.Value + towerUpgradingQueue.TowerValues.ReloadTime.Value
									UpgradeFrame.UpgradeStats2.Damage.Text = "Range: "..towerUpgradingQueue.TowerValues.Damage.Value.." --> "..UpgradePath1Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue2.Value + 1)).Damage.Value
									UpgradeFrame.UpgradePath2.UpgradeName.Text = UpgradePath2Folder:FindFirstChild(tostring(towerUpgradingQueue.TowerValues.UpgradeValue2.Value + 1)):FindFirstChild("Name").Value 
								end
								
								if towerUpgradingQueue.TowerValues:FindFirstChild("CFrameToShootAt") then
									UpgradeFrame.ChangePosition.Visible = true
								end
								
								if towerUpgradingQueue.TowerValues.UpgradeValue.Value < 5 then
									if towerUpgradingQueue.TowerValues.UpgradeValue2.Value <=  2 then
										updateUpgradeText() 
									elseif towerUpgradingQueue.TowerValues.UpgradeValue2.Value >= 2 then
										if towerUpgradingQueue.TowerValues.UpgradeValue.Value < 2 then
											updateUpgradeText()
										else
											UpgradeFrame.UpgradePath1.UpgradeButton.Text = "LOCKED"
											UpgradeFrame:FindFirstChild("UpgradeStats1").Visible = false
											UpgradeFrame.UpgradePath1.UpgradeName.Text = ""
										end
									end
								else
									UpgradeFrame.UpgradePath1.UpgradeButton.Text = "MAXED OUT" 
									UpgradeFrame:FindFirstChild("UpgradeStats1").Visible = false
									UpgradeFrame.UpgradePath1.UpgradeName.Text = ""
								end	
								
								if towerUpgradingQueue.TowerValues.UpgradeValue.Value >= 0 then
									for i = 1, towerUpgradingQueue.TowerValues.UpgradeValue.Value, 1 do
										UpgradeFrame.UpgradePath1[i].BackgroundColor3 = Color3.new(0, 0.666667, 0)
									end
								end
								
								if towerUpgradingQueue.TowerValues.UpgradeValue2.Value < 5 then
									if towerUpgradingQueue.TowerValues.UpgradeValue.Value <= 2 then
										updateUpgradeText2() 
									elseif towerUpgradingQueue.TowerValues.UpgradeValue.Value >= 2 then
										if towerUpgradingQueue.TowerValues.UpgradeValue2.Value < 2 then
											updateUpgradeText2()
										else
											UpgradeFrame.UpgradePath2.UpgradeButton.Text = "LOCKED"
											UpgradeFrame:FindFirstChild("UpgradeStats2").Visible = false
											UpgradeFrame.UpgradePath2.UpgradeName.Text = ""
										end
									end
								else
									UpgradeFrame.UpgradePath2.UpgradeButton.Text = "MAXED OUT" 
									UpgradeFrame:FindFirstChild("UpgradeStats2").Visible = false
									UpgradeFrame.UpgradePath2.UpgradeName.Text = ""
								end	

								if towerUpgradingQueue.TowerValues.UpgradeValue2.Value >= 0 then
									for i = 1, towerUpgradingQueue.TowerValues.UpgradeValue2.Value, 1 do
										UpgradeFrame.UpgradePath2[i].BackgroundColor3 = Color3.new(0, 0.666667, 0)
									end
								end
							else
								if towerUpgradingQueue and towerUpgradingQueue:FindFirstChild("RangePart") then
									towerUpgradingQueue.RangePart.Transparency = 1 
								end
							end
						end

						updateText()
						
						towerUpgradingQueue.TowerValues.TotalDamage:GetPropertyChangedSignal("Value"):Connect(updateText)
						towerUpgradingQueue.TowerValues.CurrentPriority:GetPropertyChangedSignal("Value"):Connect(updateText)
						RunService.RenderStepped:Connect(updateText)
						
						OnSendBackInfo.OnClientEvent:Connect(function(object)
							towerUpgradingQueue = object
							updateText()
						end)
						
						currentlyChoosingPosition = UpgradeFrame.ChangePosition.MouseButton1Up:Connect(function()
							canSetPosition = true
							
							currentlyUsingRay = RunService.RenderStepped:Connect(function()
								local mousePosition = UserInputService:GetMouseLocation()
								local mouseRay = camera:ViewportPointToRay(mousePosition.X, mousePosition.Y)
								local raycastParams = RaycastParams.new()
								raycastParams.FilterType = Enum.RaycastFilterType.Include
								raycastParams.FilterDescendantsInstances = {CurrentMap.PlaceableAreas:GetChildren(), CurrentMap.Paths:GetChildren(), CurrentMap.MapParts:GetChildren(), workspace.Towers:GetChildren()}

								local raycastResult = workspace:Raycast(mouseRay.Origin, mouseRay.Direction * 1000, raycastParams)

								if raycastResult and raycastResult.Instance then
									if workspace.PlaceholderTowers:FindFirstChild("SetPosition") then
										canSelectPosition = true
										local x = raycastResult.Position.X
										local y = raycastResult.Position.Y
										local z = raycastResult.Position.Z
										local newCFrame = CFrame.new(x, y, z)
										
										if towerUpgradingQueue then
											if (towerUpgradingQueue.HumanoidRootPart.Position - newCFrame.Position).Magnitude < (towerUpgradingQueue.TowerValues.Range.Value / 2) then
												workspace.PlaceholderTowers.SetPosition.BrickColor = BrickColor.new("Really blue")
											else
												workspace.PlaceholderTowers.SetPosition.BrickColor = BrickColor.new("Really red")
											end
										end
										
										towerUpgradingQueue.RangePart.Transparency = 0.5
										local goal = {CFrame = newCFrame * CFrame.Angles(0, math.rad(-180), math.rad(90))}
										local Tween = TweenService:Create(workspace.PlaceholderTowers.SetPosition, tweenInfo3, goal)
										Tween:Play()
									end
								else
									canSelectPosition = false
								end

								if canSelectPosition == false and workspace.PlaceholderTowers:FindFirstChild("SetPosition") then
									workspace.PlaceholderTowers.SetPosition.BrickColor = BrickColor.new("Really red")
								end
							end)
						end)
						
						currentlyUpgrading = UpgradeFrame.UpgradePath1.UpgradeButton.MouseButton1Up:Connect(function()
							if towerUpgradingQueue then
								if currentDebounce == false and towerUpgradingQueue then
									currentDebounce = true
									OnUpgradeTower:FireServer(towerUpgradingQueue, "Path1")
									updateText()
							
									if towerUpgradingQueue.TowerValues.UpgradeValue.Value ~= "5" then
										--playSound("rbxassetid://13865734018") 
									end
									
									wait(0.1)
									currentDebounce = false
								end
							end
						end)
						
						currentlyUpgrading2 = UpgradeFrame.UpgradePath2.UpgradeButton.MouseButton1Up:Connect(function()
							if towerUpgradingQueue then
								if currentDebounce == false and towerUpgradingQueue then
									currentDebounce2 = true
									OnUpgradeTower:FireServer(towerUpgradingQueue, "Path2")
									updateText()

									if towerUpgradingQueue.TowerValues.UpgradeValue2.Value ~= "5" then
										--playSound("rbxassetid://13865734018") 
									end

									wait(0.1) 
									currentDebounce2 = false
								end
							end
						end)
						
						UpgradeFrame.ChangePriority.MouseButton1Up:Connect(function()
							OnChangePriority:FireServer(towerUpgradingQueue)
							updateText()
						end)
						
						UpgradeFrame.UpgradePath1.UpgradeButton.MouseEnter:Connect(function()
							UpgradeFrame.UpgradeStats1.Visible = true
							UpgradeFrame.UpgradeStats2.Visible = false
						end)
						
						UpgradeFrame.UpgradePath1.UpgradeButton.MouseLeave:Connect(function()
							UpgradeFrame.UpgradeStats1.Visible = false
						end)
						
						UpgradeFrame.UpgradePath2.UpgradeButton.MouseEnter:Connect(function()
							UpgradeFrame.UpgradeStats2.Visible = true
							UpgradeFrame.UpgradeStats1.Visible = false
						end)
						
						UpgradeFrame.UpgradePath1.UpgradeButton.MouseLeave:Connect(function()
							UpgradeFrame.UpgradeStats2.Visible = false
						end)
						
						currentlySelling = UpgradeFrame.SellButton.MouseButton1Up:Connect(function()
							if towerUpgradingQueue.TowerValues.isStunned.Value == false then
								if towerUpgradingQueue then
									if currentDebounce == false and towerUpgradingQueue then 
										currentDebounce = true
										OnSellTower:FireServer(towerUpgradingQueue)
										playSound("rbxassetid://9119713951") 
										UpgradeFrame.Visible = false 
										wait(0.1)
										currentDebounce = false
									end
								end
							end
						end)
					end
				end
			end
		end
	end
end

local function endofRound(result)

end 

UserInputService.InputBegan:Connect(function(input, gameprocessed)
	if transferMoneyMenuOpen == false then
		repeat wait() until player:FindFirstChild("TowerSlots")
		if (input.KeyCode == Enum.KeyCode.One) or (input.KeyCode == Enum.KeyCode.Two) or (input.KeyCode == Enum.KeyCode.Three) or (input.KeyCode == Enum.KeyCode.Four) or (input.KeyCode == Enum.KeyCode.Five) then 
			if currentlyUsingRay then
				PlaceHolderFolder:ClearAllChildren()
				currentlyUsingRay:Disconnect()
			end
			
			if towerToPlace then
				deleteTower()
			end
			
			if input.KeyCode == Enum.KeyCode.One then
				towerToPlace = game.ReplicatedStorage.Towers:FindFirstChild(player.TowerSlots.Slot1.Value)
			elseif input.KeyCode == Enum.KeyCode.Two then
				towerToPlace = game.ReplicatedStorage.Towers:FindFirstChild(player.TowerSlots.Slot2.Value)
			elseif input.KeyCode == Enum.KeyCode.Three then
				towerToPlace = game.ReplicatedStorage.Towers:FindFirstChild(player.TowerSlots.Slot3.Value)
			elseif input.KeyCode == Enum.KeyCode.Four then
				towerToPlace = game.ReplicatedStorage.Towers:FindFirstChild(player.TowerSlots.Slot4.Value)
			elseif input.KeyCode == Enum.KeyCode.Five then
				towerToPlace = game.ReplicatedStorage.Towers:FindFirstChild(player.TowerSlots.Slot5.Value) 
			end
			
			if towerToPlace then
				setUpPlaceHolderTower() 
				UpgradeFrame.Visible = false
			end 
		elseif input.KeyCode == Enum.KeyCode.R then
			rotateTower()
		elseif input.KeyCode == Enum.KeyCode.X then
			deleteTower()
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			if workspace.PlaceholderTowers:FindFirstChildWhichIsA("Model") then
				placeTower()
			end
			
			if (workspace.PlaceholderTowers:FindFirstChild("SetPosition")) and (canSetPosition == true) then
				changePosition()
			end
			
			upgradeGUI() 
		end
	end 
end)

GameMenuGUI.TransferMoney.OpenButton.MouseButton1Up:Connect(openclosetransferMoney)
GameMenuGUI.TransferMoney.OpenPlayersButton.MouseButton1Up:Connect(openPlayerList)
GameMenuGUI.TransferMoney.SendButton.MouseButton1Up:Connect(transferMoney)
RunService.RenderStepped:Connect(setGUIInfo)
RunService.RenderStepped:Connect(changeStats)
CurrentMap.MapParts:WaitForChild("EndPart").HP.Changed:Connect(changeHealth)
OnEndOfRound.OnClientEvent:Connect(endofRound)
workspace.WorldValues.CurrentWave.Changed:Connect(changeAmountOfWaves)

repeat wait() until player.PlayerGui:FindFirstChild("GameMenu")
setUpSlots()

repeat wait() GameMenuGUI.WaveStarting.Visible = true GameMenuGUI.WaveStarting.Text = "Wave Starting in "..tostring(workspace.WorldValues.TimeRemainingUntil.Value) until workspace.WorldValues.TimeRemainingUntil.Value <= 0  
startingGame()