local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local mapBindable = require(Foundation.Utility.mapBindable)

local Types = require(Foundation.Components.Types)

local function toUDim(value) -- 4 equivalent calls inferred from this helper
	if value == nil then
		return nil
	end
	return mapBindable(value, function(offset)
		if typeof(offset) == "number" then
			return UDim.new(0, offset)
		end
		return offset
	end)
end

local function getCornerRadius(value)
	if ReactIs.isBinding(value) then
		return {
			TopLeftRadius = value,
			TopRightRadius = value,
			BottomRightRadius = value,
			BottomLeftRadius = value,
		}
	end
	if typeof(value) == "number" then
		return {
			TopLeftRadius = UDim.new(0, value),
			TopRightRadius = UDim.new(0, value),
			BottomRightRadius = UDim.new(0, value),
			BottomLeftRadius = UDim.new(0, value),
		}
	elseif typeof(value) == "UDim" then
		return {
			TopLeftRadius = value,
			TopRightRadius = value,
			BottomRightRadius = value,
			BottomLeftRadius = value,
		}
	elseif typeof(value) == "table" then
		return {
			TopLeftRadius = toUDim(value.topLeft), -- inferred equivalent call
			TopRightRadius = toUDim(value.topRight), -- inferred equivalent call
			BottomRightRadius = toUDim(value.bottomRight), -- inferred equivalent call
			BottomLeftRadius = toUDim(value.bottomLeft), -- inferred equivalent call
		}
	end
	return {}
end

local function CornerRadius(props)
	local cornerRadius = getCornerRadius(props.value)

	return React.createElement("UICorner", {
		TopLeftRadius = cornerRadius.TopLeftRadius,
		TopRightRadius = cornerRadius.TopRightRadius,
		BottomRightRadius = cornerRadius.BottomRightRadius,
		BottomLeftRadius = cornerRadius.BottomLeftRadius,
		[React.Tag] = getTestIdTag(props.testId),
	})
end

return React.memo(CornerRadius)