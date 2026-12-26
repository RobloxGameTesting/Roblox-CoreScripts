local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local MomentContext = require(script.Parent.Parent.Parent.Parent.MomentContext)
local useReactionCommit = require(script.Parent.Parent.Parent.Parent.Reactions.useReactionCommit)
local PickerItem = require(script.Parent.PickerItem)
local usePickerReactions = require(script.Parent.usePickerReactions)

local View = Foundation.View

local function ReactionPicker()
	local moment = MomentContext.useMoment()
	local store = moment.store

	local reactionCommit = useReactionCommit()
	local pickerReactions = usePickerReactions()

	local onSelect = React.useCallback(function(p, vector2: Vector2?)
		reactionCommit("pickerSelect", vector2, p)
		store.setReactionPickerOpen(false)
	end, { store.setReactionPickerOpen, reactionCommit })

	local children = {}
	for index, reaction in pickerReactions do
		children[`reaction_{reaction}`] = React.createElement(PickerItem, {
			reaction = reaction,
			index = index,
			onSelect = onSelect,
		})
	end

	return React.createElement(
		View,
		{ tag = "row align-x-center align-y-center gap-medium size-0-1400 auto-x padding-x-large" },
		children
	)
end

return React.memo(ReactionPicker)