local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local FloatingWindow = require(parent.FloatingWindow)

local Edge = FloatingWindow.Edge

local v = {
	edges = { Edge.Left, Edge.Right },
	minimumHiddenFraction = 0.25,
	visiblePixels = 28,
}
local v2 = {
	edges = { Edge.Left },
	minimumHiddenFraction = 0.25,
	visiblePixels = 28,
}
local v3 = {
	edges = { Edge.Right },
	minimumHiddenFraction = 0.25,
	visiblePixels = 28,
}

local function screenEdgeInsets(deviceBounds, edgeMargin: number) -- 2 equivalent calls inferred from this helper
	return {
		bottom = math.max(deviceBounds.bottom, edgeMargin),
		left = math.max(deviceBounds.left, edgeMargin),
		right = math.max(deviceBounds.right, edgeMargin),
		top = math.max(deviceBounds.top, edgeMargin),
	}
end

local function collapsedStashOptions(deviceBounds, edgeMargin: number) -- 1 equivalent call inferred from this helper
	local flag = edgeMargin < deviceBounds.left and deviceBounds.left > deviceBounds.right
	local flag2 = edgeMargin < deviceBounds.right and deviceBounds.right > deviceBounds.left
	if not flag and not flag2 then
		return v
	end
	if flag then
		return v3
	end
	return v2
end

local function resolveExpandedCard(data)
	if data.isPortrait then
		local top = data.deviceBounds.top
		local topStaysOpen = data.topStaysOpen
		return {
			boundsInsets = { bottom = 0, left = 0, right = 0, top = if topStaysOpen then top else 0 },
			hasRoundedCorners = topStaysOpen,
			size = UDim2.fromScale(1, 1),
			topPadding = if topStaysOpen then 0 else top,
		}
	end

	return {
		boundsInsets = screenEdgeInsets(data.deviceBounds, data.edgeMargin), -- inferred equivalent call
		hasRoundedCorners = true,
		size = UDim2.new(0, 416, 1, 0),
		topPadding = 0,
	}
end

local function resolveCardLayout(data)
	return {
		collapsed = {
			boundsInsets = screenEdgeInsets(data.deviceBounds, data.edgeMargin), -- inferred equivalent call
			stashOptions = collapsedStashOptions(data.deviceBounds, data.edgeMargin), -- inferred equivalent call
		},
		expanded = resolveExpandedCard(data),
	}
end

return resolveCardLayout