local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EnemiesFolder = ReplicatedStorage:WaitForChild("Enemies")
local map = workspace:WaitForChild("CurrentMap"):FindFirstChildWhichIsA("Folder")
local enemy = {}

function enemy.Spawn(name, quantity, spawnPart)
	local enemyExists = EnemiesFolder:FindFirstChild(name)
	
	if enemyExists then
		for i = 1, quantity do
			local newEnemy = enemyExists:Clone()
			
			newEnemy.HumanoidRootPart.CFrame = CFrame.new(spawnPart.Position.X + math.random(-.5, .5), spawnPart.Position.Y, spawnPart.Position.Z + math.random(-.5, .5))
			newEnemy.Humanoid.MaxHealth *= #game.Players:GetPlayers()
			newEnemy.Humanoid.Health *= #game.Players:GetPlayers()
			newEnemy.Parent = workspace.Enemies
			
			for _, part in pairs(newEnemy:GetChildren()) do
				if part:IsA("Part") then
					part:SetNetworkOwner(nil) 
				end
			end

			wait(0.25)
		end
	else
		warn("stop hacking")
	end
end

function enemy.setPath()
	local Humanoid = enemy.Humanoid
	local Animator = Humanoid:FindFirstChildOfClass("Animator")
	local AnimationsFolder = enemy:WaitForChild("Animations")

	local CurrentMap = workspace.CurrentMap:FindFirstChildWhichIsA("Folder")
	local EndPart = CurrentMap.MapParts:WaitForChild("EndPart")
	local HumanoidRootPart = enemy:WaitForChild("HumanoidRootPart")

	local loadedAnimations = {
		Animator:LoadAnimation(AnimationsFolder.WalkAnimation),
	}

	local function deathOfEnemy()
		enemy:Destroy()
	end

	Humanoid.Died:Connect(deathOfEnemy)

	loadedAnimations[1].Priority = Enum.AnimationPriority.Idle
	loadedAnimations[1]:Play()

	for i = 1, #CurrentMap.Waypoints:GetChildren() do
		Humanoid:MoveTo(CurrentMap.Waypoints[tostring(i)].Position)
		Humanoid.MoveToFinished:Wait()

		if (CurrentMap.Waypoints[tostring(i)].Position - HumanoidRootPart.Position).Magnitude > 0.5 then
			Humanoid:MoveTo(CurrentMap.Waypoints[tostring(i)].Position)
			Humanoid.MoveToFinished:Wait()
		end
	end

	Humanoid:MoveTo(CurrentMap.MapParts.EndPart.Position)

	while wait() do
		if HumanoidRootPart and Humanoid then
			if Humanoid.Health > 0 then
				if (EndPart.Position - NPC.HumanoidRootPart.Position).Magnitude < 0.5 then
					EndPart.HP.Value -= Humanoid.Health
					deathOfEnemy() 
				end
			end
		end
	end
end

return enemy