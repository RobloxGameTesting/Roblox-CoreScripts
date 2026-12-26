local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Reactions = require(parent.Reactions)

local ContentReactionsStoreTypes = require(SduiSharedContent.Stores.ContentReactionsStoreTypes)
local AddReactionButton = require(SduiSharedContent.Components.AddReactionButton)
local useOptimisticReactions = require(SduiSharedContent.Components.useOptimisticReactions)

local getLocalPlayerUserId = DataHydration.DataHydrationUtils.getLocalPlayerUserId

local View = Foundation.View

local function findReaction(p, optimisticReactions)
	local reactionType = p.reactionType
	local v
	for _, optimisticReaction in optimisticReactions do
		if optimisticReaction.reactionType == reactionType then
			if optimisticReaction.hasUserAppliedReaction then
				return optimisticReaction
			end
			v = v or optimisticReaction
		end
	end
	if v then
		return v
	end
	return {
		emoteId = p.emoteId,
		reactionType = reactionType,
		hasUserAppliedReaction = false,
	}
end

local function SduiReactions(props)
	local onReactionActivated = props.onReactionActivated
	local flag = onReactionActivated ~= nil and getLocalPlayerUserId() ~= nil and not props.isDisabled

	local optimisticReactions, fn = useOptimisticReactions(props.id, props.reactions, onReactionActivated)

	local result = React.useMemo(function()
		local reactionTypes = {}
		local availableByType = {}
		local availableReactions = props.availableReactions or {}
		for _, availableReaction in availableReactions do
			local reactionType = availableReaction.reactionType
			if Reactions.Constants.ReactionIconMappings[reactionType] then
				availableByType[reactionType] = availableReaction
				table.insert(reactionTypes, reactionType)
			end
		end
		return { reactionTypes = reactionTypes, availableByType = availableByType }
	end, { props.availableReactions })

	local selectedReactions = React.useMemo(function()
		local reactionTypeSet = {}
		for _, optimisticReaction in optimisticReactions do
			if optimisticReaction.hasUserAppliedReaction then
				reactionTypeSet[optimisticReaction.reactionType] = true
			end
		end
		return reactionTypeSet
	end, { optimisticReactions })

	local function selectReaction(key)
		fn(findReaction(result.availableByType[key], optimisticReactions))
	end

	local children = {}
	local layoutOrder = 0
	local v = false

	for _, optimisticReaction in optimisticReactions do
		if Reactions.Constants.ReactionIconMappings[optimisticReaction.reactionType] then
			local reactionCount = if props.areReactionCountsVisible then optimisticReaction.reactionCount or 0 else nil
			layoutOrder += 1
			v = v or reactionCount ~= 0
			children[`Reaction_{optimisticReaction.emoteId}`] = React.createElement(Reactions.ReactionPill, {
				reactionType = optimisticReaction.reactionType,
				count = reactionCount,
				isSelected = optimisticReaction.hasUserAppliedReaction,
				onActivated = if flag
					then function()
						fn(optimisticReaction)
					end
					else nil,

				layoutOrder = layoutOrder,
				testId = `reaction-{optimisticReaction.emoteId}`,
			})
		end
	end

	if flag and #result.reactionTypes > 0 then
		children.AddReaction = React.createElement(AddReactionButton, {
			layoutOrder = 0,
			reactions = result.reactionTypes,
			selectedReactions = selectedReactions,
			onReactionSelected = selectReaction,
		})
	elseif not v then
		return nil
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		testId = "reactions",
		tag = "row wrap align-y-center gap-small size-full-0 auto-y",
	}, children)
end

return SduiReactions