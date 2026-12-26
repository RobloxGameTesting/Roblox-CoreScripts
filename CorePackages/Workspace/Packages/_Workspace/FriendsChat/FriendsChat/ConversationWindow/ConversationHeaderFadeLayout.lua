local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local function getHeaderOverlapPadding(object)
	return object:map(function(value: number)
		return UDim.new(0, -value)
	end)
end

local function getHeaderVisibleHeight(height, fade)
	if type(fade) == "number" then
		local remaining = 1 - math.clamp(fade, 0, 1)
		return height:map(function(value: number)
			return value * remaining
		end)
	end
	if fade ~= nil then
		return React.joinBindings({
			height = height,
			fade = fade,
		}):map(function(value)
			return value.height * (1 - math.clamp(value.fade, 0, 1))
		end)
	end
	return height
end

local function getContentTopPadding(height, visibleHeight, canvasY)
	return React.joinBindings({
		height = height,
		visibleHeight = visibleHeight,
		canvasY = canvasY,
	}):map(function(data)
		local clamped = math.max(data.height - data.canvasY, 0)
		local min = math.min(data.height - data.visibleHeight, clamped)
		return data.height - min
	end)
end

local function getHeaderInteractable(value)
	if type(value) == "number" then
		return value < 1
	elseif value ~= nil then
		return value:map(function(value: number)
			return value < 1
		end)
	end
	return true
end

return {
	getHeaderOverlapPadding = getHeaderOverlapPadding,
	getHeaderVisibleHeight = getHeaderVisibleHeight,
	getContentTopPadding = getContentTopPadding,
	getHeaderInteractable = getHeaderInteractable,
}