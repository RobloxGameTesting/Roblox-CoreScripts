local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local LeaderboardStore = require(parent.LeaderboardStore)

local TeamEntryView = require(Package.Components.Presentation.TeamEntryView)
local EntryView = require(Package.Components.Presentation.EntryView)
local computeStatColumns = require(Package.Common.computeStatColumns)

local signal = Signals.createSignal({})
local signal2 = Signals.createSignal(0)

local function TeamListView(props)
	local teamEntry = props.teamEntry
	local players = teamEntry.players

	local signalState = SignalsReact.useSignalState(if players then players.getAllData else signal)

	local signalState2 = SignalsReact.useSignalState(if players then players.getCount else signal2)
	local layoutOrder = SignalsReact.useSignalBinding(teamEntry.order)

	local flag = not (props.isNeutral and (not props.hasNonNeutralTeams or signalState2 == 0))

	if props.isNeutral and signalState2 == 0 then
		return nil
	end

	local children = {}

	if flag then
		children.TeamHeader = React.createElement(TeamEntryView, {
			name = teamEntry.name,
			color = teamEntry.color,
			order = teamEntry.order,
			teamStats = teamEntry.stats,
			statColumns = props.statColumns,
			statWidth = props.statWidth,
			rowHeight = props.columnHeaderHeight,
		})
	end

	if players then
		local teamOrder = teamEntry.order(false)

		local userId
		local minOrder = math.huge
		for k in pairs(signalState) do
			local playerEntry = props.leaderboardStore.getPlayerEntry(k, false)
			local order = if playerEntry then playerEntry.order(false) else 0
			local flag2 = order == minOrder and userId ~= nil and userId > k.UserId
			if order < minOrder or flag2 then
				minOrder = order
				userId = k.UserId
			end
		end

		for player in pairs(signalState) do
			children[`Player_{player.UserId}`] = React.createElement(EntryView, {
				player = player,
				leaderboardStore = props.leaderboardStore,
				statColumns = props.statColumns,
				statWidth = props.statWidth,
				teamOrder = teamOrder,
				onActivated = props.onActivated,
				rowHeight = props.rowHeight,
				isCurrentUser = props.localPlayer ~= nil and player == props.localPlayer,
				rowRefForward = if player.UserId == userId then props.firstRowRefForward else nil,
			})
		end
	end

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = layoutOrder,
	}, children)
end

return React.memo(TeamListView)