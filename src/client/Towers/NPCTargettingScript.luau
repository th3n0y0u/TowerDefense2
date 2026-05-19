local NPC = script.Parent
local Humanoid = NPC:WaitForChild("Humanoid")
local Animator = Humanoid:WaitForChild("Animator")
local EnemiesFolder = workspace.Enemies
local TweenService = game:GetService("TweenService")

local ValuesFolder = NPC:WaitForChild("TowerValues")
local AnimationsFolder = NPC:WaitForChild("TowerAnimations")
local SoundsFolder = NPC:WaitForChild("TowerSounds")
local Damage = ValuesFolder:WaitForChild("Damage")
local Range = ValuesFolder:WaitForChild("Range")
local SPA = ValuesFolder:WaitForChild("SPA")

local CurrentPriority = NPC.TowerValues:WaitForChild("CurrentPriority")
local isStunned = NPC.TowerValues:WaitForChild("isStunned")
local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

local Animations = {
	Animator:LoadAnimation(AnimationsFolder.IdleAnimation),
	Animator:LoadAnimation(AnimationsFolder.AttackAnimation),
	Animator:LoadAnimation(AnimationsFolder.AttackAnimation2),
	Animator:LoadAnimation(AnimationsFolder.AttackAnimation3),
	Animator:LoadAnimation(AnimationsFolder.TakeDownAnimation)
}

local BeginPart = workspace.CurrentMap:FindFirstChildWhichIsA("Folder").MapParts.BeginPart

local Target = nil

local function targetFunction()
	for i, enemy in pairs(EnemiesFolder:GetChildren()) do
		if enemy.Humanoid.Health > 0 then
			local function calculateDistance()
				if CurrentPriority.Value == "Closest" then
					if (NPC.HumanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude < (NPC.HumanoidRootPart.Position - Target.Position).Magnitude then
						if (NPC.HumanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude < (Range.Value / 2) then
							Target = enemy.HumanoidRootPart
						end
					end
				elseif CurrentPriority.Value == "Farthest" then
					if (NPC.HumanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude > (NPC.HumanoidRootPart.Position - Target.Position).Magnitude then
						if (NPC.HumanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude < (Range.Value / 2) then
							Target = enemy.HumanoidRootPart
						end 
					end
				elseif CurrentPriority.Value == "Strongest" then
					if (NPC.HumanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude < (Range.Value / 2) then
						if Target.Parent.Humanoid.Health < enemy.Humanoid.Health then
							Target = enemy.HumanoidRootPart 
						end
					end
				elseif CurrentPriority.Value == "Weakest" then
					if (NPC.HumanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude < (Range.Value / 2) then
						if Target.Parent.Humanoid.Health > enemy.Humanoid.Health then
							Target = enemy.HumanoidRootPart 
						end
					end
				end
			end
			
			if Target then
				if (NPC.HumanoidRootPart.Position - Target.Position).Magnitude < (Range.Value / 2) then
					calculateDistance()
				else
					Target = nil
				end
			else
				if (NPC.HumanoidRootPart.Position - enemy.HumanoidRootPart.Position).Magnitude < (Range.Value / 2) then
					Target = enemy.HumanoidRootPart 
				end
			end
		end
	end
end

local function attackEnemy()
	if Target then
		if Target.Parent then
			if Target.Parent.Humanoid.Health > 0 then
				if (Target.Position.Y - NPC.HumanoidRootPart.Position.Y) < 0.2 and (Target.Position.Y - NPC.HumanoidRootPart.Position.Y) > -0.2 then
					local randomNumber = math.random(2, 4)
					local newVector = Vector3.new(Target.Position.X, NPC.HumanoidRootPart.Position.Y, Target.Position.Z)
					local goal = {Position = Target.Position}
					local goal2 = {CFrame = CFrame.lookAt(NPC.HumanoidRootPart.Position, newVector, NPC.HumanoidRootPart.CFrame.UpVector)}
					local Tween2 = TweenService:Create(NPC.HumanoidRootPart, tweenInfo2, goal2)
					
					Tween2:Play()
					
					if randomNumber == 2 then
						SoundsFolder.AttackSound1:Play()
					else
						SoundsFolder.AttackSound2:Play()
					end
					
					Target.Parent.Humanoid:TakeDamage(Damage.Value)
					Target.Parent.LastHit.Value = NPC
					NPC.TowerValues.Owner.Value.leaderstats.Cash.Value += (Damage.Value / 25)
					NPC.TowerValues.TotalDamage.Value += Damage.Value
					
					if Target.Parent.Humanoid.Health <= 0 then
						if Target.Parent:FindFirstChild("CanTakeDown") then
							local newAnimation = Target.Parent.Humanoid.Animator:LoadAnimation(AnimationsFolder.EnemyTakeDownAnimation)
							NPC.HumanoidRootPart.CFrame = CFrame.new(NPC.HumanoidRootPart.Position,Vector3.new(Target.Position.X, NPC.HumanoidRootPart.Position.Y, Target.Position.Z))
							Target.CFrame = NPC.HumanoidRootPart.CFrame * CFrame.new(0 ,0, -.895)
							Target.CFrame = CFrame.new(Target.Position, Vector3.new(NPC.HumanoidRootPart.Position.X, Target.Position.Y, NPC.HumanoidRootPart.Position.Z))
							Target.Anchored = true
							Animations[5]:Play()
							newAnimation:Play() 
							wait(newAnimation.Length)
							Target.Anchored = false
							for index, joint in pairs(Target.Parent:GetDescendants()) do
								if joint:IsA("Motor6D") then
									local socket = Instance.new("BallSocketConstraint")
									local a1 = Instance.new("Attachment")
									local a2 = Instance.new("Attachment")
									a1.Parent = joint.Part0
									a2.Parent = joint.Part1
									socket.Parent = joint.Parent
									socket.Attachment0 = a1
									socket.Attachment1 = a2
									a1.CFrame = joint.C0
									a2.CFrame = joint.C1
									socket.LimitsEnabled = true
									socket.TwistLimitsEnabled = true
									joint:Destroy()
								end
							end

							wait(3)
							Target.Parent:Destroy()
						end
					end
					
					Animations[randomNumber].Priority = Enum.AnimationPriority.Action4
					Animations[randomNumber]:Play()
					NPC.Sword.Blade.Beam.Enabled = true 
					wait(Animations[randomNumber].Length)
					NPC.Sword.Blade.Beam.Enabled = false  
					Animations[randomNumber]:Stop()
					
					if randomNumber == 2 then
						SoundsFolder.AttackSound1:Stop()
					else
						SoundsFolder.AttackSound2:Stop() 
					end
				else
					Target = nil
				end
			else
				Target = nil
			end
		else
			Target = nil
		end
	end
end

Animations[1].Priority = Enum.AnimationPriority.Idle
Animations[1]:Play() 

while wait(SPA.Value) do
	if isStunned.Value == false then
		targetFunction()
		attackEnemy()
	elseif isStunned.Value == true then
		NPC.TowerValues.TimeStunned.Value = 10
		repeat wait(1) NPC.TowerValues.TimeStunned.Value -= 1 if isStunned.Value == false then NPC.TowerValues.TimeStunned.Value = 0 end until NPC.TowerValues.TimeStunned.Value == 0
		isStunned.Value = false
	end
end 