local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local LeaderboardStore = require(parent.LeaderboardStore)

local StatCell = require(Package.Components.Presentation.StatCell)
local LeaderboardRowShell = require(Package.Components.Presentation.LeaderboardRowShell)
local PeopleCell = require(Package.Components.Presentation.PeopleCell)
local resolveDisplayName = require(Package.Common.resolveDisplayName)
local Constants = require(Package.Common.Constants)
local computeStatColumns = require(Package.Common.computeStatColumns)

local FFlagPlayerListContrastingTeamText = require(Package.Flags.FFlagPlayerListContrastingTeamText)

local TEAM_LAYOUT_MULTIPLIER = Constants.TEAM_LAYOUT_MULTIPLIER

local signal = Signals.createSignal({})

local selection = { Selectable = true }

local function buildEntryViewElement(props, playerEntry, layoutOrder, onActivated, rowRef, selection, tokens)
	local rowHeight = props.rowHeight
	local statColumns = props.statColumns or {}

	local children = {
		PeopleCell = React.createElement(PeopleCell, {
			displayName = resolveDisplayName(props.player),
			player = props.player,
			layoutOrder = 1,
			truncate = true,
		}),
	}

	for i, statColumn in ipairs(statColumns) do
		local data = if playerEntry then playerEntry.stats.getData(statColumn.name, false) else nil
		children[`Stat_{statColumn.name}`] = React.createElement(StatCell, {
			statName = statColumn.name,
			playerStat = data,
			statWidth = props.statWidth,
			rowHeight = rowHeight,
			layoutOrder = i + 1,
			fontStyle = if FFlagPlayerListContrastingTeamText then tokens.Typography.BodySmall else nil,
			textStyle = if FFlagPlayerListContrastingTeamText then tokens.Color.Content.Default else nil,
		})
	end

	return React.createElement(LeaderboardRowShell, {
		rowHeight = rowHeight,
		layoutOrder = layoutOrder,
		isHighlighted = props.isCurrentUser == true,
		showDivider = true,
		onActivated = onActivated,
		rowRef = rowRef,
		selection = selection,
	}, children)
end

local function useEntryViewCore(data)
	local ref = React.useRef(nil)

	local callback = React.useCallback(function()
		if data.onActivated then
			local absolutePosition = if ref.current then ref.current.AbsolutePosition else nil
			data.onActivated(data.player, absolutePosition, ref.current)
		end
	end, { data.player, data.onActivated })

	local playerEntry = data.leaderboardStore.getPlayerEntry(data.player, false)

	SignalsReact.useSignalState(if playerEntry then playerEntry.stats.getAllData else signal)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if playerEntry and data.teamOrder ~= nil then
				return data.teamOrder * TEAM_LAYOUT_MULTIPLIER + playerEntry.order(p)
			end
			return data.layoutOrder or 0
		end)
	end, { playerEntry, data.teamOrder, data.layoutOrder })
	local signalBinding = SignalsReact.useSignalBinding(computed)

	return ref, playerEntry, signalBinding, callback
end

local function EntryView(p)
	local entryViewCore, playerEntry, signalBinding, onActivated = useEntryViewCore(p)
	local tokens = if FFlagPlayerListContrastingTeamText then useTokens() else nil

	local rowRefForward = p.rowRefForward
	local rowRef = React.useCallback(function(current)
		entryViewCore.current = current
		if rowRefForward then
			if typeof(rowRefForward) == "function" then
				rowRefForward(current)
			else
				rowRefForward.current = current
			end
		end
	end, { entryViewCore, rowRefForward })

	return buildEntryViewElement(
		p,
		playerEntry,
		signalBinding,
		onActivated,
		rowRef,
		selection,
		tokens
	)
end

return React.memo(EntryView)