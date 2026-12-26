local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local GameTranslator = require(RobloxGui.Modules.GameTranslator)
local React = require(CorePackages.Packages.React)
local Cryo = require(CorePackages.Packages.Cryo)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)

local useLeaderboardStore = PlayerList.Hooks.useLeaderboardStore

local StatEntryView = PlayerList.Presentation.StatEntryView

local function StatEntryContainer(props)
	local leaderboardStore = useLeaderboardStore()

	local data = leaderboardStore.getGameStatsList().getData(props.statName, false)

	local statName = React.useMemo(function()
		return GameTranslator:TranslateGameText(CoreGui, props.statName)
	end, { props.statName })

	local statValue = SignalsReact.useSignalBinding(Signals.createComputed(function(p)
		return if props.stat then props.stat(p) else "-"
	end))
	local layoutOrder = SignalsReact.useSignalBinding(Signals.createComputed(function(p)
		return if data then data.order(p) else math.huge
	end))

	local v = {
		statName = statName,
		statValue = statValue,
		layoutOrder = layoutOrder,
	}

	local joined = Cryo.Dictionary.join(v, props)

	return React.createElement(StatEntryView, joined)
end

return React.memo(StatEntryContainer)