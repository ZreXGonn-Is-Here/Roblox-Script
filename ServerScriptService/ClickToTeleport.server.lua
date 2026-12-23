-- ClickToTeleport.server.lua
-- Place this Script in ServerScriptService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local REMOTE_NAME = "ClickToTeleportRequest"
local MAX_DISTANCE = 150
local COOLDOWN_SECONDS = 0.75

local teleportRequest = ReplicatedStorage:FindFirstChild(REMOTE_NAME)

if not teleportRequest then
	teleportRequest = Instance.new("RemoteEvent")
	teleportRequest.Name = REMOTE_NAME
	teleportRequest.Parent = ReplicatedStorage
elseif not teleportRequest:IsA("RemoteEvent") then
	error(REMOTE_NAME .. " exists but is not a RemoteEvent")
end

local lastRequestAt = {}

local function getCharacterParts(player)
	local character = player.Character
	if not character then
		return nil, nil, nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not root or humanoid.Health <= 0 then
		return nil, nil, nil
	end

	return character, humanoid, root
end

teleportRequest.OnServerEvent:Connect(function(player, requestedPosition)
	-- Never trust client-provided data without validating it.
	if typeof(requestedPosition) ~= "Vector3" then
		return
	end

	local now = os.clock()
	local previousRequest = lastRequestAt[player] or 0

	if now - previousRequest < COOLDOWN_SECONDS then
		return
	end

	local character, humanoid, root = getCharacterParts(player)
	if not character then
		return
	end

	if (requestedPosition - root.Position).Magnitude > MAX_DISTANCE then
		return
	end

	lastRequestAt[player] = now

	-- Confirm there is a walkable, collidable surface near the requested point.
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character }
	raycastParams.IgnoreWater = true

	local rayOrigin = requestedPosition + Vector3.new(0, 12, 0)
	local rayDirection = Vector3.new(0, -60, 0)
	local groundResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)

	if not groundResult then
		return
	end

	if groundResult.Normal.Y < 0.65 then
		return
	end

	local groundPart = groundResult.Instance
	if not groundPart:IsA("BasePart") or not groundPart.CanCollide then
		return
	end

	local destinationPosition = groundResult.Position + Vector3.new(0, 3.5, 0)

	-- Reject destinations occupied by other collidable parts.
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = { character }

	local blockers = workspace:GetPartBoundsInBox(
		CFrame.new(destinationPosition),
		Vector3.new(3, 5, 3),
		overlapParams
	)

	for _, part in ipairs(blockers) do
		if part:IsA("BasePart") and part.CanCollide then
			return
		end
	end

	local currentRotation = root.CFrame.Rotation
	character:PivotTo(CFrame.new(destinationPosition) * currentRotation)

	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero

	humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
end)

Players.PlayerRemoving:Connect(function(player)
	lastRequestAt[player] = nil
end)
