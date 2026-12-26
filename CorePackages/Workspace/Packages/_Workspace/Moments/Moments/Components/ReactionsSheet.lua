local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)

local FFlagMomentsUseSharedReactions = require(Moments.Flags.FFlagMomentsUseSharedReactions)

local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local LocalizationService = game:GetService("LocalizationService")

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local abbreviateCount = Localization.abbreviateCount

local reaction =
	if FFlagMomentsUseSharedReactions then require(parent.Reactions.Reaction) else MomentsCommon.Components.Reaction
local ReactionSize = MomentsCommon.Enums.ReactionSize

local useConfiguration = require(Moments.Hooks.useConfiguration)

local v = { title = "Feature.Moments.Label.Reactions" }

local function ReactionsSheet(props)
	local localization = useLocalization(v)
	local configuration = useConfiguration("android_tv_enabled", false)

	local children = React.useMemo(function()
		local children = {}

		for layoutOrder, reactionCount in ipairs(props.reactionCounts) do
			if reactionCount.count <= 0 then
				continue
			end

			children[reactionCount.reaction] = React.createElement(View, {
				tag = "row align-y-center gap-xsmall auto-xy padding-xsmall",
				LayoutOrder = layoutOrder,
			}, {
				Icon = React.createElement(reaction, {
					reactionType = reactionCount.reaction,
					size = ReactionSize.XSmall,
					layoutOrder = 1,
				}),
				Count = React.createElement(Text, {
					Text = abbreviateCount(reactionCount.count, LocalizationService.RobloxLocaleId),
					LayoutOrder = 2,
					tag = "auto-xy text-body-medium content-emphasis",
				}),
			})
		end

		return children
	end, { props.reactionCounts })

	return React.createElement(Sheet.Root, {
		isOpen = true,
		onClose = props.onClose,
		preferCenterSheet = true,
		size = Foundation.Enums.DialogSize.Large,
	}, {
		Header = React.createElement(Sheet.Header, nil, {
			Title = React.createElement(Text, {
				Text = localization.title,
				tag = "auto-xy text-heading-small content-emphasis",
			}),
		}),
		Content = React.createElement(Sheet.Content, if configuration then { Selectable = false } else nil, {
			ReactionsContainer = React.createElement(
				View,
				{ tag = "row wrap align-y-center gap-small size-full-0 auto-y padding-bottom-large" },
				children
			),
		}),
	})
end

return ReactionsSheet