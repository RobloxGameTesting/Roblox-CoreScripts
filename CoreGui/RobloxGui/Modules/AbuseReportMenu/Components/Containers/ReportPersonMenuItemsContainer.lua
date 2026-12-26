local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui.RobloxGui
local React = require(CorePackages.Packages.React)
local Cryo = require(CorePackages.Packages.Cryo)

local getMenuItemsFromConfigs = require(AbuseReportMenu.MenuConfigs.getMenuItemsFromConfigs)
local getMenuItemSizings = require(AbuseReportMenu.Utility.getMenuItemSizings)
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)
local ReportPlayerMenuItemConfigList = require(AbuseReportMenu.MenuConfigs.Players.ReportPlayerMenuItemConfigList)
local reportPersonUIStateReducer = require(AbuseReportMenu.Reducers.reportPersonUIStateReducer)
local handlePreselectedPlayer = require(AbuseReportMenu.Utility.handlePreselectedPlayer)

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local VoiceUsersByProximity = require(RobloxGui.Modules.VoiceChat.VoiceUsersByProximity)
local Constants2 = require(CorePackages.Workspace.Packages.VoiceChatCore).Constants

local PlayerMenuActions = Constants.PlayerMenuActions

local defineFastFlag = game:DefineFastFlag("PreselectedPlayerReportBugfix", false)

local function alphabeticalSort(a, b): boolean
	return a.Name:lower() < b.Name:lower()
end

local function ReportPersonMenuItemsContainer(props)
	local menuItemSizings = getMenuItemSizings()
	local v, fn = React.useReducer(reportPersonUIStateReducer, Constants.InitPersonUIState)

	React.useEffect(function()
		if props.utilityProps.isReportTabVisible ~= true then
			return
		end
		props.utilityProps.analyticsDispatch({
			type = Constants.AnalyticsActions.SwitchToPersonInitialSelections,
		})

		if
			defineFastFlag
			and (
				not default:UserVoiceEnabled()
				or default:GetVoiceJoinProgress() == Constants2.VOICE_JOIN_PROGRESS.Suspended
			)
		then
			if props.utilityProps.preselectedPlayer then
				handlePreselectedPlayer(
					props.utilityProps.preselectedPlayer,
					false,
					fn,
					props.utilityProps.analyticsDispatch
				)
			end
			fn({ type = PlayerMenuActions.SetVoiceEnabled, enabled = false })
			return
		end

		default:asyncInit()
			:andThen(function()
				if props.utilityProps.preselectedPlayer then
					handlePreselectedPlayer(
						props.utilityProps.preselectedPlayer,
						true,
						fn,
						props.utilityProps.analyticsDispatch
					)
				end
				fn({ type = PlayerMenuActions.SetVoiceEnabled, enabled = true })
			end)
			:catch(function()
				if props.utilityProps.preselectedPlayer then
					handlePreselectedPlayer(
						props.utilityProps.preselectedPlayer,
						false,
						fn,
						props.utilityProps.analyticsDispatch
					)
				end
			end)
	end, { props.utilityProps.isReportTabVisible })

	React.useEffect(
		function()
			local players = {}
			if v.methodOfAbuse == Constants.AbuseMethods.VoiceChat then
				local recentUsersInteractionData = default:getRecentUsersInteractionData()

				for _, v2 in pairs(recentUsersInteractionData) do
					table.insert(players, v2.player)
				end

				table.sort(players, alphabeticalSort)
			elseif
				v.methodOfAbuse == Constants.AbuseMethods.TextChat
				or v.methodOfAbuse == Constants.AbuseMethods.Other
				or v.methodOfAbuse == Constants.AbuseMethods.Avatar
				or v.methodOfAbuse == nil
			then
				players = Players:GetPlayers()
				table.sort(players, alphabeticalSort)
			end

			local flag = false
			local flag2 = false

			players = Cryo.List.filter(players, function(player): boolean
				if v.preselectedPlayer and player.UserId == v.preselectedPlayer.UserId then
					flag = true
				end
				if v.allegedAbuser and player.UserId == v.allegedAbuserId then
					flag2 = true
				end

				return player ~= Players.LocalPlayer and player.UserId > 0
			end)

			fn({ type = PlayerMenuActions.UpdatePlayerNameMap, playerObjects = players })
			if v.preselectedPlayer and flag then
				fn({
					type = Constants.PlayerMenuActions.UpdateAbuser,
					abuseId = v.preselectedPlayer.UserId,
					abuser = v.preselectedPlayer,
				})

				fn({
					type = Constants.PlayerMenuActions.SetPreselectedPlayer,
					player = nil,
				})
			elseif not flag2 then
				fn({
					type = Constants.PlayerMenuActions.UpdateAbuser,
					abuseId = nil,
					abuser = nil,
				})
			end
		end,
		{
			v.methodOfAbuse,
			v.isVoiceEnabled,
			props.utilityProps.isReportTabVisible,
			v.preselectedPlayer,
		}
	)

	local menuItems = getMenuItemsFromConfigs(
		v,
		fn,
		props.utilityProps,
		ReportPlayerMenuItemConfigList,
		props.isSmallPortraitViewport
	)

	local joined = Cryo.Dictionary.join({
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, menuItemSizings.ItemPadding),
		}),
	}, menuItems)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		MenuItems = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, joined),
	})
end

return ReportPersonMenuItemsContainer