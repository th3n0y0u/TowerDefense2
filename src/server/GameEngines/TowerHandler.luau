local tower = {}
local TweenService = game:GetService("TweenService")
local TowersFolder = game.ReplicatedStorage:WaitForChild("Towers")
local TowerUpgradesFolder = game.ReplicatedStorage:WaitForChild("TowerUpgrades")
local EventsFolder = game.ReplicatedStorage:WaitForChild("Events")
local OnSendBackInfo = EventsFolder:WaitForChild("OnSendBackInfo")
local CurrentMap = game.Workspace.CurrentMap:FindFirstChildWhichIsA("Folder")
local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out) 

function tower.Spawn(player, name, cframe, weapon)
	if player.TowerSlots.TowerCount.Value < game.ServerScriptService.GameEngines.ServerHandler.TowerCap.Value then
		local towerExists = TowersFolder:FindFirstChild(name)
		
		if towerExists then
			if player.leaderstats.Cash.Value >= towerExists.TowerValues.Price.Value then
				local newTower = towerExists:Clone()
				
				newTower.HumanoidRootPart.CFrame = cframe
				newTower.TowerValues.Owner.Value = player
				
				if newTower.TowerValues:FindFirstChild("CFrameToShootAt") then
					newTower.TowerValues.CFrameToShootAt.Value = CFrame.new(CurrentMap.Waypoints["1"].Position) * CFrame.Angles(0, math.rad(-180), math.rad(90))
					local newVector = Vector3.new(newTower.TowerValues.CFrameToShootAt.Value.Position.X, newTower.HumanoidRootPart.Position.Y, newTower.TowerValues.CFrameToShootAt.Value.Position.Z)
					local goal2 = {CFrame = CFrame.lookAt(newTower.HumanoidRootPart.Position, newVector, newTower.HumanoidRootPart.CFrame.UpVector)}
					local Tween = TweenService:Create(newTower.HumanoidRootPart, tweenInfo2, goal2)
					Tween:Play()
				end
				
				newTower.Parent = workspace.Towers
				player.leaderstats.Cash.Value -= towerExists.TowerValues.Price.Value
				player.TowerSlots.TowerCount.Value += 1
			end
		end
	end
end

function tower.Sell(player, object)
	if player and object then
		if object.TowerValues.isStunned.Value == false then
			if object.TowerValues.Owner.Value == player then
				player.leaderstats.Cash.Value += (object.TowerValues.Price.Value / 3)
				player.TowerSlots.TowerCount.Value -= 1
				object:Destroy()
				workspace.TemporaryItems:ClearAllChildren()
			end
		end
	end
end

function tower.ChangePosition(player, object, position)
	if player and object then
		if (object.HumanoidRootPart.Position - position.Position).Magnitude < (object.TowerValues.Range.Value / 2) then
			object.TowerValues.CFrameToShootAt.Value = CFrame.new(position.Position) * CFrame.Angles(0, math.rad(-180), math.rad(90))
		end
	end
end

function tower.Upgrade(player, object, path)
	if (player) and (object) and (object:FindFirstChild("TowerValues")) and (object:FindFirstChild("RangePart")) then
		if object.TowerValues.Owner.Value == player then
			local UpgradeValue = object.TowerValues.UpgradeValue
			local UpgradeValue2 = object.TowerValues.UpgradeValue2
			local ObjectUpgradeFolder = TowerUpgradesFolder:FindFirstChild(object.Name):FindFirstChild("UpgradePath")
			local ObjectUpgradeFolder2 = TowerUpgradesFolder:FindFirstChild(object.Name):FindFirstChild("UpgradePath2") 
			
			if ObjectUpgradeFolder and ObjectUpgradeFolder2 then
				if path == "Path1" then
					if UpgradeValue.Value < 5 then
						local function setUpUpgrade()
							if ObjectUpgradeFolder:FindFirstChild(tostring(UpgradeValue.Value + 1)) then
								if player.leaderstats.Cash.Value >= ObjectUpgradeFolder[tostring(UpgradeValue.Value + 1)].Price.Value then
									UpgradeValue.Value += 1
									
									if ObjectUpgradeFolder[tostring(UpgradeValue.Value)]:FindFirstChild(object.Name) then 
										local newTower = ObjectUpgradeFolder[tostring(UpgradeValue.Value)]:FindFirstChild(object.Name):Clone() 
										local newCFrame = Vector3.new(object.HumanoidRootPart.Position.X, object.HumanoidRootPart.Position.Y + newTower.TowerValues.YOffset.Value, object.HumanoidRootPart.Position.Z)
										newTower.Parent = game.Workspace.Towers
										newTower.HumanoidRootPart.CFrame = CFrame.new(newCFrame)
										newTower.TowerValues.Range.Value = object.TowerValues.Range.Value
										newTower.TowerValues.Damage.Value = object.TowerValues.Damage.Value
										newTower.TowerValues.SPA.Value = object.TowerValues.SPA.Value
										newTower.TowerValues.Owner.Value = object.TowerValues.Owner.Value
										newTower.TowerValues.UpgradeValue.Value = object.TowerValues.UpgradeValue.Value
										newTower.TowerValues.UpgradeValue2.Value = object.TowerValues.UpgradeValue2.Value
										newTower.TowerValues.Price.Value = object.TowerValues.Price.Value
										
										if newTower.TowerValues:FindFirstChild("CFrameToShootAt") then
											newTower.TowerValues.CFrameToShootAt.Value = CFrame.new(CurrentMap.Waypoints["1"].Position) * CFrame.Angles(0, math.rad(-180), math.rad(90))
										end
										
										object:Destroy()
										object = newTower
										
										OnSendBackInfo:FireClient(object.TowerValues.Owner.Value, object)
									end
									
									object.TowerValues.Range.Value += ObjectUpgradeFolder[tostring(UpgradeValue.Value)].Range.Value 
									object.TowerValues.Damage.Value += ObjectUpgradeFolder[tostring(UpgradeValue.Value)].Damage.Value
									object.TowerValues.SPA.Value += ObjectUpgradeFolder[tostring(UpgradeValue.Value)].SPA.Value
									player.leaderstats.Cash.Value -= ObjectUpgradeFolder[tostring(UpgradeValue.Value)].Price.Value
									object.TowerValues.Price.Value += ObjectUpgradeFolder[tostring(UpgradeValue.Value)].Price.Value
								end
							end
						end
						
						if UpgradeValue2.Value <= 2 then
							setUpUpgrade()
						elseif UpgradeValue2.Value > 2 then
							if UpgradeValue.Value < 2 then
								setUpUpgrade()
							end
						end
					end
					elseif path == "Path2" then
					if UpgradeValue2.Value < 5 then
						local function setUpUpgrade()
							if ObjectUpgradeFolder2:FindFirstChild(tostring(UpgradeValue2.Value + 1)) then
								if player.leaderstats.Cash.Value >= ObjectUpgradeFolder2[tostring(UpgradeValue2.Value + 1)].Price.Value then
									UpgradeValue2.Value += 1
									
									if ObjectUpgradeFolder2[tostring(UpgradeValue2.Value)]:FindFirstChild(object.Name) then
										local newTower = ObjectUpgradeFolder2[tostring(UpgradeValue2.Value)]:FindFirstChild(object.Name):Clone() 
										local newCFrame = Vector3.new(object.HumanoidRootPart.Position.X, object.HumanoidRootPart.Position.Y + newTower.TowerValues.YOffset.Value, object.HumanoidRootPart.Position.Z)
										newTower.Parent = game.Workspace.Towers
										newTower.HumanoidRootPart.CFrame = CFrame.new(newCFrame) 
										newTower.TowerValues.Range.Value = object.TowerValues.Range.Value
										newTower.TowerValues.Damage.Value = object.TowerValues.Damage.Value
										newTower.TowerValues.SPA.Value = object.TowerValues.SPA.Value
										newTower.TowerValues.Owner.Value = object.TowerValues.Owner.Value
										newTower.TowerValues.UpgradeValue.Value = object.TowerValues.UpgradeValue.Value
										newTower.TowerValues.UpgradeValue2.Value = object.TowerValues.UpgradeValue2.Value
										newTower.TowerValues.Price.Value = object.TowerValues.Price.Value 
										
										if newTower.TowerValues:FindFirstChild("CFrameToShootAt") then
											newTower.TowerValues.CFrameToShootAt.Value = CFrame.new(CurrentMap.Waypoints["1"].Position) * CFrame.Angles(0, math.rad(-180), math.rad(90))
										end
										
										object:Destroy()
										object = newTower
										
										OnSendBackInfo:FireClient(object.TowerValues.Owner.Value, object)
									end
									
									object.TowerValues.Range.Value += ObjectUpgradeFolder2[tostring(UpgradeValue2.Value)].Range.Value 
									object.TowerValues.Damage.Value += ObjectUpgradeFolder2[tostring(UpgradeValue2.Value)].Damage.Value
									object.TowerValues.SPA.Value += ObjectUpgradeFolder2[tostring(UpgradeValue2.Value)].SPA.Value
									player.leaderstats.Cash.Value -= ObjectUpgradeFolder2[tostring(UpgradeValue2.Value)].Price.Value
									object.TowerValues.Price.Value += ObjectUpgradeFolder2[tostring(UpgradeValue2.Value)].Price.Value
								end
							end
						end

						if UpgradeValue.Value <= 2 then
							setUpUpgrade()
						elseif UpgradeValue.Value > 2 then
							if UpgradeValue2.Value < 2 then
								setUpUpgrade()
							end
						end
					end
				end
			end
		end
	end
end

function tower.changePriority(player, object) 
	if object and player then
		if object.TowerValues.Owner.Value == player then
			if object.TowerValues.CurrentPriority.Value == "Closest" then
				object.TowerValues.CurrentPriority.Value = "Farthest"
			elseif object.TowerValues.CurrentPriority.Value == "Farthest" then
				object.TowerValues.CurrentPriority.Value = "Strongest"
			elseif object.TowerValues.CurrentPriority.Value == "Strongest" then
				object.TowerValues.CurrentPriority.Value = "Weakest"
			elseif object.TowerValues.CurrentPriority.Value == "Weakest" then
				object.TowerValues.CurrentPriority.Value = "Closest"
			end
		end
	end
end

return tower
