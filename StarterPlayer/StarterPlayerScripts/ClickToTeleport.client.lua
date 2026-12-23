-- ClickToTeleport.client.lua
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local teleportRequest = ReplicatedStorage:WaitForChild("ClickToTeleportRequest")

local MAX_RAY_DISTANCE = 1000

local function getClickedGround(screenPosition)
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end

	local ray = camera:ViewportPointToRay(screenPosition.X, screenPosition.Y)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local character = player.Character
	raycastParams.FilterDescendantsInstances = character and { character } or {}
	raycastParams.IgnoreWater = true

	return workspace:Raycast(
		ray.Origin,
		ray.Direction * MAX_RAY_DISTANCE,
		raycastParams
	)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	local isMouseClick = input.UserInputType == Enum.UserInputType.MouseButton1
	local isTouchTap = input.UserInputType == Enum.UserInputType.Touch

	if not isMouseClick and not isTouchTap then
		return
	end

	local result = getClickedGround(input.Position)
	if not result then
		return
	end

	if not result.Instance:IsA("BasePart") or not result.Instance.CanCollide then
		return
	end

	teleportRequest:FireServer(result.Position)
end)
