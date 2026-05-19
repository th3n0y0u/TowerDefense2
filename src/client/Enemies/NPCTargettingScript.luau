local NPC = script.Parent
local Humanoid = NPC.Humanoid
local Animator = Humanoid:FindFirstChildOfClass("Animator")
local AnimationsFolder = NPC:WaitForChild("Animations")
local PathfindingService = game:GetService("PathfindingService")

local CurrentMap = workspace.CurrentMap:FindFirstChildWhichIsA("Folder")
local EndPart = CurrentMap.MapParts:WaitForChild("EndPart")
local HumanoidRootPart = NPC:WaitForChild("HumanoidRootPart")

local loadedAnimations = {
	Animator:LoadAnimation(AnimationsFolder.WalkAnimation),
}

NPC.HumanoidRootPart.CanCollide = false
NPC.Humanoid.BreakJointsOnDeath = false

local path = PathfindingService:CreatePath(
	{
		AgentRadius = 2;
	}
)

local function deathOfEnemy()
	for index, joint in pairs(script.Parent:GetDescendants()) do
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
	NPC:Destroy()
end

NPC.HumanoidRootPart:SetNetworkOwner(nil)
Humanoid.Died:Connect(deathOfEnemy)

for i = 1, #CurrentMap.Waypoints:GetChildren(), 1 do
	local success, errormessage = pcall(function()
		path:ComputeAsync(HumanoidRootPart.Position, CFrame.new(CurrentMap.Waypoints[tostring(i)].Position.X + (math.random(-1, 1) / 5), CurrentMap.Waypoints[tostring(i)].Position.Y, CurrentMap.Waypoints[tostring(i)].Position.Z + (math.random(-1, 1) / 5)).Position)
	end)

	if success then
		local Waypoints = path:GetWaypoints()
		loadedAnimations[1].Priority = Enum.AnimationPriority.Idle
		loadedAnimations[1]:Play()

		for i, waypoint in pairs(Waypoints) do
			for i, v in pairs(workspace.Traps:GetChildren()) do
				if (v.Position - NPC.HumanoidRootPart.Position).Magnitude < 1 then 
					repeat wait(1)
						if v and v.HP.Value > 0 then
							--animation here
							v.HP.Value -= 1
						end
					until v == nil or v.HP.Value <= 0
				end
			end
			
			Humanoid:MoveTo(waypoint.Position)
			Humanoid.MoveToFinished:Wait()
		end
	else
		warn(errormessage)
	end
end

while wait() do
	Humanoid:MoveTo(CurrentMap.MapParts.EndPart.Position)

	if HumanoidRootPart and Humanoid then
		if Humanoid.Health > 0 and HumanoidRootPart then
			if (EndPart.Position - NPC.HumanoidRootPart.Position).Magnitude < 10 then
				EndPart.HP.Value -= Humanoid.Health
				NPC:Destroy()
			end
		end
	end
end