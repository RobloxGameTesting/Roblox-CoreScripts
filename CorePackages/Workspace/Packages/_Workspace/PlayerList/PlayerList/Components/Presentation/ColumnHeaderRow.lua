local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text

local LeaderboardRowShell = require(Package.Components.Presentation.LeaderboardRowShell)
local PeopleCell = require(Package.Components.Presentation.PeopleCell)
local LeaderboardTextCell = require(Package.Components.Presentation.LeaderboardTextCell)
local FFlagPlayerListContrastingTeamText = require(Package.Flags.FFlagPlayerListContrastingTeamText)

local computeStatColumns = require(Package.Common.computeStatColumns)

local GameTextTranslatorContext = require(Package.Common.GameTextTranslatorContext)
local getPeopleHeaderLabel = require(Package.Common.getPeopleHeaderLabel)
local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)

local function ColumnHeaderRow(props)
	local gameTextTranslator
	if FFlagPlayerListLocalizeGameText then
		gameTextTranslator = React.useContext(GameTextTranslatorContext)
	end

	local peopleHeaderLabel = if FFlagPlayerListLocalizeGameText then getPeopleHeaderLabel() else "People"
	local statColumns = props.statColumns or {}

	local children = {
		PeopleHeader = React.createElement(PeopleCell, {
			displayName = peopleHeaderLabel,
			layoutOrder = 1,
			textTag = "size-full text-caption-small text-align-x-left content-emphasis",
		}),
	}

	for i, statColumn in ipairs(statColumns) do
		if FFlagPlayerListContrastingTeamText then
			children[`StatHeader_{statColumn.name}`] = React.createElement(Text, {
				Text = if gameTextTranslator then gameTextTranslator(statColumn.name) else statColumn.name,
				Size = UDim2.fromOffset(props.statWidth, props.headerHeight),
				LayoutOrder = i + 1,
				tag = "text-caption-small text-align-x-left clip content-emphasis",
			})
		else
			children[`StatHeader_{statColumn.name}`] = React.createElement(LeaderboardTextCell, {
				text = if gameTextTranslator then gameTextTranslator(statColumn.name) else statColumn.name,
				width = props.statWidth,
				rowHeight = props.headerHeight,
				layoutOrder = i + 1,
				textTag = "size-full text-caption-small text-align-x-left content-emphasis",
			})
		end
	end

	return React.createElement(LeaderboardRowShell, {
		rowHeight = props.headerHeight,
		layoutOrder = props.layoutOrder,
	}, children)
end

return React.memo(ColumnHeaderRow)