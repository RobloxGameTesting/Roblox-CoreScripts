local Constants = require(script.Constants)
local ReactionType = require(script.Enums.ReactionType)
local ReactionSize = require(script.Enums.ReactionSize)
local ReactionTrigger = require(script.Enums.ReactionTrigger)
local Reaction = require(script.Components.Reaction)
local ReactionButton = require(script.Components.ReactionButton)
local ReactionChip = require(script.Components.ReactionChip)
local ReactionPicker = require(script.Components.ReactionPicker)
local ReactionPickerPopover = require(script.Components.ReactionPickerPopover)
local ReactionPill = require(script.Components.ReactionPill)
local ReactionExplosion = require(script.Components.ReactionExplosion)
local applyReactionTrigger = require(script.Utils.applyReactionTrigger)
local abbreviateReactionCount = require(script.Utils.abbreviateReactionCount)
local getTopReactions = require(script.Utils.getTopReactions)
local reactionTypeFromEmojiName = require(script.Utils.reactionTypeFromEmojiName)

return {
	Constants = Constants,
	Enums = {
		ReactionType = ReactionType,
		ReactionSize = ReactionSize,
		ReactionTrigger = ReactionTrigger,
	},

	Utils = {
		applyReactionTrigger = applyReactionTrigger,
		abbreviateReactionCount = abbreviateReactionCount,
		getTopReactions = getTopReactions,
		reactionTypeFromEmojiName = reactionTypeFromEmojiName,
	},

	Reaction = Reaction,
	ReactionButton = ReactionButton,
	ReactionChip = ReactionChip,
	ReactionPicker = ReactionPicker,
	ReactionPickerPopover = ReactionPickerPopover,
	ReactionPill = ReactionPill,
	ReactionExplosion = ReactionExplosion,
	["jest.config"] = script["jest.config"],
}