local TnSAvatarIdentification = script:FindFirstAncestor("TnSAvatarIdentification")

local GetFFlagReportAnythingFixConvexHullCalculation = require(TnSAvatarIdentification.Flags.GetFFlagReportAnythingFixConvexHullCalculation)

local CoreGui = game:GetService("CoreGui")

local function getViewportInfo()
	assert(CoreGui, "getViewportInfo requires CoreGui to be available")

	local fullscreenTestGuiAvatarID = CoreGui:FindFirstChild("_FullscreenTestGui_AvatarID")
	if not fullscreenTestGuiAvatarID then
		fullscreenTestGuiAvatarID = Instance.new("ScreenGui")
		fullscreenTestGuiAvatarID.Name = "_FullscreenTestGui_AvatarID"
		fullscreenTestGuiAvatarID.Parent = CoreGui
		fullscreenTestGuiAvatarID.ScreenInsets = Enum.ScreenInsets.None
	end

	local deviceTestGuiAvatarID = CoreGui:FindFirstChild("_DeviceTestGui_AvatarID")
	if not deviceTestGuiAvatarID then
		deviceTestGuiAvatarID = Instance.new("ScreenGui")
		deviceTestGuiAvatarID.Name = "_DeviceTestGui_AvatarID"
		deviceTestGuiAvatarID.Parent = CoreGui
		deviceTestGuiAvatarID.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end

	local offset = deviceTestGuiAvatarID.AbsolutePosition - fullscreenTestGuiAvatarID.AbsolutePosition
	local offset2 = fullscreenTestGuiAvatarID.AbsolutePosition
		+ fullscreenTestGuiAvatarID.AbsoluteSize
		- (deviceTestGuiAvatarID.AbsolutePosition + deviceTestGuiAvatarID.AbsoluteSize)
	local insets = { left = offset.X, top = offset.Y, right = offset2.X, bottom = offset2.Y }

	return {
		width = fullscreenTestGuiAvatarID.AbsoluteSize.X,
		height = fullscreenTestGuiAvatarID.AbsoluteSize.Y,
		insets = insets,
	}
end

local vector2 = Vector2.new(0, 0)
local vector2_2 = Vector2.new(math.huge, math.huge)

local function fn(vector: Vector2): boolean -- 1 equivalent call inferred from this helper
	return vector.Y < 0 or vector.Y > 1 or vector.X < 0 or vector.X > 1
end

function worldToFullViewportPointNormalized(worldPoint: Vector3, object: Camera, data): (Vector2, number, boolean)
	local viewportPoint = object:WorldToViewportPoint(worldPoint)
	local vector2 = Vector2.new(
		(viewportPoint.X + data.insets.left) / data.width,
		(viewportPoint.Y + data.insets.top) / data.height
	)

	return vector2, viewportPoint.Z, not fn(vector2) and viewportPoint.Z > 0 -- inferred equivalent call
end

function getViewportCorners(list, object, data)
	local currentVector2 = vector2_2
	local currentVector2_2 = vector2
	local count = 0
	for _, worldPoint in ipairs(list) do
		assert(data, "getViewportCorners requires viewportInfo")
		local vector2_3, _, v = worldToFullViewportPointNormalized(worldPoint, object, data)
		local vector2_4 = vector2_3

		if not v then
			vector2_4 = Vector2.new(math.clamp(vector2_4.X, 0, 1), math.clamp(vector2_4.Y, 0, 1))
		end

		if GetFFlagReportAnythingFixConvexHullCalculation() then
			if v then
				count += 1
			end
		else
			count += 1
		end

		currentVector2 = currentVector2:Min(vector2_4)
		currentVector2_2 = currentVector2_2:Max(vector2_4)
	end

	if count <= 2 then
		return vector2_2, vector2
	end

	return currentVector2, currentVector2_2
end

function shouldIgnoreLocalCharacter(instance): boolean
	local head = instance:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head.LocalTransparencyModifier >= 0.95
	end
	return false
end

function getLocalCharacterPosition(instance)
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return nil
	end
	return humanoidRootPart.Position
end

return {
	getViewportInfo = getViewportInfo,
	getViewportCorners = getViewportCorners,
	worldToFullViewportPointNormalized = worldToFullViewportPointNormalized,
	shouldIgnoreLocalCharacter = shouldIgnoreLocalCharacter,
	getLocalCharacterPosition = getLocalCharacterPosition,
	defaultMin = vector2_2,
}