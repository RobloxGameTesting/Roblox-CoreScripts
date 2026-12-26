local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text

local LeaderboardStore = require(parent.LeaderboardStore)

local StatCell = require(Package.Components.Presentation.StatCell)
local Constants = require(Package.Common.Constants)
local computeStatColumns = require(Package.Common.computeStatColumns)

local GameTextTranslatorContext = require(Package.Common.GameTextTranslatorContext)
local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)
local usePreferredTransparencyBinding = require(Package.Hooks.usePreferredTransparencyBinding)
local getContrastingContentStyle = require(Package.Common.getContrastingContentStyle)
local FFlagPlayerListContrastingTeamText = require(Package.Flags.FFlagPlayerListContrastingTeamText)

local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences

local ROW_FLEX_TAG = Constants.ROW_FLEX_TAG
local TEAM_LAYOUT_MULTIPLIER = Constants.TEAM_LAYOUT_MULTIPLIER

local function TeamEntryView(props)
	local gameTextTranslator =
		if FFlagPlayerListLocalizeGameText then React.useContext(GameTextTranslatorContext) else nil

	local signalBinding = SignalsReact.useSignalBinding(props.name)

	local text = if FFlagPlayerListLocalizeGameText
		then React.useMemo(function()
			return if gameTextTranslator then signalBinding:map(gameTextTranslator) else signalBinding
		end, { gameTextTranslator, signalBinding })
		else signalBinding

	local color = SignalsReact.useSignalBinding(props.color)
	local preferences = if FFlagPlayerListContrastingTeamText then usePreferences() else nil

	local preferredTransparency = if preferences
		then (if preferences.preferredTransparency ~= nil then preferences.preferredTransparency else 1)
		else nil

	local pt = if FFlagPlayerListContrastingTeamText then nil else usePreferredTransparencyBinding()
	local tokens = if FFlagPlayerListContrastingTeamText then useTokens() else nil

	local textStyle = if FFlagPlayerListContrastingTeamText
		then React.useMemo(function()
			local overMedia_200 = tokens.Color.OverMedia.OverMedia_200
			return color:map(function(color: Color3)
				return getContrastingContentStyle(color, 0.5, {
					Color3 = overMedia_200.Color3,
					Transparency = overMedia_200.Transparency * preferredTransparency,
				}, tokens.DarkMode.Content.Emphasis, tokens.LightMode.Content.Emphasis)
			end)
		end, { color, preferredTransparency, tokens })
		else nil

	local rowHeight = props.rowHeight

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if props.order then
				return props.order(p) * TEAM_LAYOUT_MULTIPLIER
			end
			return props.layoutOrder or 0
		end)
	end, { props.order, props.layoutOrder })
	local layoutOrder = SignalsReact.useSignalBinding(computed)

	local children = {
		NameLabel = if FFlagPlayerListContrastingTeamText
			then React.createElement(Text, {
				Text = text,
				LayoutOrder = 1,
				tag = "fill size-0-full text-label-small text-align-x-left clip",
				textStyle = textStyle,
			})
			else React.createElement(
				View,
				{ LayoutOrder = 1, tag = "fill size-0-full clip" },
				{
					Label = React.createElement(Text, {
						Text = text,
						tag = "size-full text-label-small text-align-x-left content-emphasis",
					}),
				}
			),
	}

	if props.statColumns then
		for i, statColumn in ipairs(props.statColumns) do
			local data = if props.teamStats then props.teamStats.getData(statColumn.name, false) else nil
			children[`TeamStat_{statColumn.name}`] = React.createElement(StatCell, {
				statName = statColumn.name,
				playerStat = data,
				statWidth = props.statWidth,
				rowHeight = rowHeight,
				layoutOrder = i + 1,
				textTag = if FFlagPlayerListContrastingTeamText then nil else "text-label-small content-emphasis",
				fontStyle = if FFlagPlayerListContrastingTeamText then tokens.Typography.LabelSmall else nil,
				textStyle = textStyle,
			})
		end
	end

	local backgroundStyle = if FFlagPlayerListContrastingTeamText
		then React.useMemo(function()
			return color:map(function(color: Color3)
				return { Color3 = color, Transparency = 0.5 }
			end)
		end, { color })
		else React.useMemo(function()
			return React.joinBindings({
				color = color,
				pt = pt,
			}):map(function(value)
				return { Color3 = value.color, Transparency = 0.5 * value.pt }
			end)
		end, { color, pt })

	if FFlagPlayerListContrastingTeamText then
		return React.createElement(View, {
			Size = UDim2.new(1, 0, 0, rowHeight),
			backgroundStyle = backgroundStyle,
			LayoutOrder = layoutOrder,
			selection = Constants.NOT_SELECTABLE,
			testId = "team-entry-view",
			tag = ROW_FLEX_TAG,
		}, children)
	end

	return React.createElement(View, {
		Size = UDim2.new(1, 0, 0, rowHeight),
		backgroundStyle = backgroundStyle,
		LayoutOrder = layoutOrder,
		selection = Constants.NOT_SELECTABLE,
		testId = "team-entry-view",
	}, {
		RowContent = React.createElement(View, { tag = `size-full {ROW_FLEX_TAG}` }, children),
	})
end

return React.memo(TeamEntryView)