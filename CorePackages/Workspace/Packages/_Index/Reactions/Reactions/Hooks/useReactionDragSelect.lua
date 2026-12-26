local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local React = require(parent.React)

local ReactionType = require(Reactions.Enums.ReactionType)
local playReactionHoverHaptic = require(Reactions.Utils.playReactionHoverHaptic)
local toGuiSpace = require(Reactions.Utils.toGuiSpace)

local function containsPoint(guiObject, guiSpace: Vector2): boolean -- 1 equivalent call inferred from this helper
	local absolutePosition = guiObject.AbsolutePosition
	local position = absolutePosition + guiObject.AbsoluteSize
	return guiSpace.X >= absolutePosition.X
		and guiSpace.X <= position.X
		and guiSpace.Y >= absolutePosition.Y
		and guiSpace.Y <= position.Y
end

local function findReactionAt(current, vector2: Vector2)
	for k, item in current do
		if containsPoint(item, toGuiSpace(vector2, item)) then -- inferred equivalent call
			return k, item
		end
	end
	return nil, nil
end

local function useReactionDragSelect(current)
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef({})
	local ref3 = React.useRef({})

	local hoveredReaction, setHoveredReaction = React.useState(nil)
	local ref4 = React.useRef(nil)

	local callback = React.useCallback(function(current)
		if ref4.current == current then
			return
		end
		ref4.current = current
		setHoveredReaction(current)
		if current ~= nil then
			playReactionHoverHaptic()
		end
	end, {})

	local getButtonRef = React.useCallback(function(key)
		local current = ref3.current
		local v = current[key]
		if v == nil then
			v = function(p)
				ref2.current[key] = p
			end
			current[key] = v
		end
		return v
	end, {})

	local onDragMoved = React.useCallback(function(vector2: Vector2)
		local reactionAt = findReactionAt(ref2.current, vector2)
		callback(reactionAt)
	end, { callback })

	local onDragEnded = React.useCallback(function(vector2: Vector2?)
		callback(nil)
		if vector2 == nil then
			return
		end
		local reactionAt, guiObject = findReactionAt(ref2.current, vector2)
		if reactionAt ~= nil and guiObject ~= nil then
			ref.current(reactionAt, guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2)
		end
	end, { callback })

	return {
		hoveredReaction = hoveredReaction,
		getButtonRef = getButtonRef,
		onDragMoved = onDragMoved,
		onDragEnded = onDragEnded,
	}
end

return useReactionDragSelect