local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text

local LeaderboardTextCell = require(script.Parent.LeaderboardTextCell)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local LeaderboardStore = require(parent.LeaderboardStore)

local FormatStatString = require(Package.Common.FormatStatString)
local FFlagPlayerListContrastingTeamText = require(Package.Flags.FFlagPlayerListContrastingTeamText)

local function StatCell(props)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if props.playerStat then
				local playerStat = props.playerStat(p)
				return FormatStatString(playerStat)
			end
			return "-"
		end)
	end, { props.playerStat })
	local text = SignalsReact.useSignalBinding(computed)

	if FFlagPlayerListContrastingTeamText then
		return React.createElement(Text, {
			Text = text,
			Size = UDim2.fromOffset(props.statWidth, props.rowHeight),
			LayoutOrder = props.layoutOrder,
			tag = "text-align-x-left text-truncate-end clip",
			fontStyle = props.fontStyle,
			textStyle = props.textStyle,
		})
	end

	return React.createElement(LeaderboardTextCell, {
		text = text,
		width = props.statWidth,
		rowHeight = props.rowHeight,
		layoutOrder = props.layoutOrder,
		textTag = `size-full text-align-x-left text-truncate-end {props.textTag or "text-body-small content-default"}`,
	})
end

return React.memo(StatCell)