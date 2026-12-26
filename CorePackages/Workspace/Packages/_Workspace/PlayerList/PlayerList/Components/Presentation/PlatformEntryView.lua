local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local LocalizationService = game:GetService("LocalizationService")
local NumberLocalization = require(parent.Localization).NumberLocalization

local Constants = require(Package.Common.Constants)
local FormatStatString = require(Package.Common.FormatStatString)
local LeaderboardRowShell = require(Package.Components.Presentation.LeaderboardRowShell)
local LeaderboardTextCell = require(Package.Components.Presentation.LeaderboardTextCell)
local PeopleCell = require(Package.Components.Presentation.PeopleCell)

local FFlagPlayerListPlatformLeaderboardAbbreviateScores = require(Package.Flags.FFlagPlayerListPlatformLeaderboardAbbreviateScores)
local FFlagPlayerListContrastingTeamText = require(Package.Flags.FFlagPlayerListContrastingTeamText)

local _ = {
	Rank = "Rank",
	People = "People",
	Score = "-",
}

local signal = Signals.createSignal(nil)
local defineFastString = game:DefineFastString("PlatformLeaderboardUnrankedLabel", "100+")

local signal2 = Signals.createSignal(nil)

local function formatScoreCell(p: number?)
	if FFlagPlayerListPlatformLeaderboardAbbreviateScores then
		return FormatStatString(p)
	end
	if p == nil then
		return "-"
	end
	return NumberLocalization.localize(p, LocalizationService.RobloxLocaleId)
end

local function formatRankCell(p: number?)
	return if p ~= nil then tostring(p) else defineFastString
end

local function rankToLayoutOrder(p: number?): number?
	return if p ~= nil then p else 1_000_000
end

local function PlatformEntryViewImpl(props)
	local isHeader = props.isHeader == true

	local signalBinding = SignalsReact.useSignalBinding(props.scoreGetter or signal)
	local signalBinding2 = SignalsReact.useSignalBinding(props.rankGetter or signal2)

	local scoreLabel = props.scoreLabel
	local text = React.useMemo(function()
		if isHeader then
			return scoreLabel or "-"
		end
		return signalBinding:map(formatScoreCell)
	end, { isHeader, signalBinding, scoreLabel })

	local rankHeaderText = props.rankHeaderText
	local text2 = React.useMemo(function()
		if isHeader then
			return rankHeaderText or "Rank"
		end
		return signalBinding2:map(formatRankCell)
	end, { isHeader, signalBinding2, rankHeaderText })

	local displayName = if isHeader then props.peopleHeaderText or "People" else props.displayName or "-"

	local layoutOrder = React.useMemo(function()
		if props.layoutOrder ~= nil then
			return props.layoutOrder
		end
		return signalBinding2:map(rankToLayoutOrder)
	end, { props.layoutOrder, signalBinding2 })

	local textTag = isHeader and "size-full text-caption-small text-align-x-left content-muted"
		or "size-full text-body-small text-align-x-left content-default"
	local textTag2 = isHeader and "size-full text-caption-small text-align-x-right content-muted"
		or "size-full text-body-small text-align-x-right content-default"
	local textTag3 = isHeader and "size-full text-caption-small text-align-x-left content-muted" or nil
	local rowHeight = props.rowHeight
		or (if isHeader then Constants.PLATFORM_HEADER_HEIGHT else Constants.PLATFORM_ROW_HEIGHT)
	local rankWidth = props.rankWidth or Constants.PLATFORM_RANK_WIDTH
	local scoreWidth = props.scoreWidth or Constants.PLATFORM_SCORE_WIDTH

	return React.createElement(LeaderboardRowShell, {
		rowHeight = rowHeight,
		layoutOrder = layoutOrder,
		isHighlighted = props.isViewer == true and props.highlightViewerRow ~= false,
		showDivider = props.showDivider == true,
		flexTag = Constants.PLATFORM_ROW_FLEX_TAG,
	}, {
		RankCell = if FFlagPlayerListContrastingTeamText
			then React.createElement(Text, {
				Text = text2,
				Size = UDim2.fromOffset(rankWidth, rowHeight),
				LayoutOrder = 1,
				tag = {
					["text-align-x-left clip"] = true,
					["text-caption-small content-muted"] = isHeader,
					["text-body-small content-default"] = not isHeader,
				},
			})
			else React.createElement(LeaderboardTextCell, {
				text = text2,
				width = rankWidth,
				rowHeight = rowHeight,
				layoutOrder = 1,
				textTag = textTag,
			}),
		PeopleCell = React.createElement(PeopleCell, {
			displayName = displayName,
			layoutOrder = 2,
			textTag = textTag3,
			truncate = not isHeader,
		}),
		ScoreCell = if FFlagPlayerListContrastingTeamText
			then React.createElement(Text, {
				Text = text,
				Size = UDim2.fromOffset(scoreWidth, rowHeight),
				LayoutOrder = 3,
				tag = {
					["text-align-x-right clip"] = true,
					["text-caption-small content-muted"] = isHeader,
					["text-body-small content-default"] = not isHeader,
				},
			})
			else React.createElement(LeaderboardTextCell, {
				text = text,
				width = scoreWidth,
				rowHeight = rowHeight,
				layoutOrder = 3,
				textTag = textTag2,
			}),
	})
end

return React.memo(PlatformEntryViewImpl)