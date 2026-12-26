local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local Promise = require(CorePackages.Packages.Promise)
local enumerate = require(CorePackages.Packages.enumerate)

local UIBlox = require(CorePackages.Packages.UIBlox)
local withStyle = UIBlox.Core.Style.withStyle

local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local Constants = require(RobloxGui.Modules.VoiceChat.Constants)

local GetFFlagVoiceARUnblockingUnmutingEnabled = require(RobloxGui.Modules.Flags.GetFFlagVoiceARUnblockingUnmutingEnabled)

local ReportActionSelection = require(script.Parent.ReportActionSelection)
local ReportActionAreYouSure = require(script.Parent.ReportActionAreYouSure)

local result = enumerate("ReportPages", {
	SelectActions = 1,
	ConfirmAction = 2,
})

local ReportConfirmationContainer = Roact.PureComponent:extend("ReportConfirmationContainer")

local function closeMenu() end

ReportConfirmationContainer.defaultProps = {
	blockingUtility = BlockingUtility,
	voiceChatServiceManager = default,
	isVoiceReport = false,
	closeMenu = closeMenu,
}

ReportConfirmationContainer.validateProps = t.interface({
	player = t.strictInterface({
		UserId = t.number,
		Name = t.string,
		DisplayName = t.string,
	}),
	isVoiceReport = t.boolean,
	closeMenu = t.callback,
	blockingAnalytics = t.optional(t.table),
	reportAbuseAnalytics = t.optional(t.table),
})

local function getIsPlayerBlockedByUserId(blockingUtility, userId) -- 1 equivalent call inferred from this helper
	return Promise.new(function(resolve, _)
		resolve(blockingUtility:IsPlayerBlockedByUserId(userId))
	end)
end

function ReportConfirmationContainer:init()
	local player = self.props.player
	local participants = self.props.voiceChatServiceManager.participants

	self:setState({ absoluteWidth = 0 })

	if self.props.onSizeChanged then
		self.props.onSizeChanged:Connect(function(p)
			self:setState({ absoluteWidth = p.X })
		end)
	end
	local participant = participants[tostring(player.UserId)]

	self.userFullName = player.DisplayName .. "(@" .. player.Name .. ")"

	function self.onMuteCheckboxActivated(muteFlipped)
		self:setState({ muteFlipped = muteFlipped })
	end

	function self.onBlockCheckboxActivated(blockFlipped)
		self:setState({ blockFlipped = blockFlipped })
	end

	function self.processMuteAndBlocking()
		local blockFlipped = self.state.blockFlipped
		local muteFlipped = self.state.muteFlipped

		if blockFlipped and not self.state.targetInitiallyBlocked then
			local blockPlayerAsync = self.props.blockingUtility:BlockPlayerAsync(player)

			if blockPlayerAsync then
				self.props.blockingAnalytics:action("SettingsHub", "blockUser", {
					blockeeUserId = player.UserId,
				})
			end
		elseif
			not blockFlipped
			and self.state.targetInitiallyBlocked
			and GetFFlagVoiceARUnblockingUnmutingEnabled()
			and self.props.blockingUtility:UnblockPlayerAsync(player)
		then
			self.props.blockingAnalytics:action("SettingsHub", "unblockUser", {
				blockeeUserId = player.UserId,
			})
		end

		local participant = self.props.voiceChatServiceManager.participants[tostring(player.UserId)]

		if muteFlipped and not self.state.targetInitiallyVoiceMuted then
			self.props.blockingUtility:MutePlayer(player)
			self.props.reportAbuseAnalytics:reportEventAndIncrement("muteUser")

			if participant and not participant.isMutedLocally then
				self.props.voiceChatServiceManager:ToggleMutePlayer(
					player.UserId,
					Constants.VOICE_CONTEXT_TYPE.REPORT_MENU
				)
			end
		elseif
			not muteFlipped
			and self.state.targetInitiallyVoiceMuted
			and GetFFlagVoiceARUnblockingUnmutingEnabled()
		then
			self.props.blockingUtility:UnmutePlayer(player)
			self.props.reportAbuseAnalytics:reportEventAndIncrement("unmuteUser")

			if participant and participant.isMutedLocally then
				self.props.voiceChatServiceManager:ToggleMutePlayer(
					player.UserId,
					Constants.VOICE_CONTEXT_TYPE.REPORT_MENU
				)
			end
		end

		self.props.closeMenu()
	end

	function self.onActionSelectionDoneActivated(blockFlipped, muteFlipped)
		self:setState({
			blockFlipped = blockFlipped,
			muteFlipped = muteFlipped,
		})

		if
			not blockFlipped and not muteFlipped
			or muteFlipped == self.state.targetInitiallyVoiceMuted and blockFlipped == self.state.targetInitiallyBlocked
		then
			self.processMuteAndBlocking()
		else
			self:setState({ currentPage = result.ConfirmAction })
		end
	end

	function self.onYesOrNoConfirmation()
		self.processMuteAndBlocking()
	end

	function self.onYesOrNoCancel()
		self:setState({ currentPage = result.SelectActions })
	end

	self:setState({ currentPage = result.SelectActions })

	if participant then
		self:setState({
			targetInitiallyVoiceMuted = participant.isMutedLocally,
			muteFlipped = participant.isMutedLocally,
		})
	else
		self:setState({
			targetInitiallyVoiceMuted = false,
			muteFlipped = false,
		})
	end

	getIsPlayerBlockedByUserId(self.props.blockingUtility, player.UserId):andThen(function(p) -- inferred equivalent call
		self:setState({
			targetInitiallyBlocked = p,
			blockFlipped = p,
		})
	end)
end

function ReportConfirmationContainer:renderContent()
	local currentPage = self.state.currentPage

	local uiScale = 1.3

	if self.props.onSizeChanged then
		local absoluteWidth = self.state.absoluteWidth

		if absoluteWidth >= 800 then
			uiScale = 1.3
		elseif absoluteWidth > 600 then
			uiScale = 1
		else
			uiScale = absoluteWidth / 600
		end
	end

	local muteFlipped = self.state.muteFlipped ~= nil and self.state.muteFlipped
	local blockFlipped = self.state.blockFlipped ~= nil and self.state.blockFlipped
	local element = Roact.createElement(ReportActionSelection, {
		titleText = RobloxTranslator:FormatByKey("Feature.SettingsHub.Heading.Report.ThanksForReport"),
		subtitleText = RobloxTranslator:FormatByKey("Feature.SettingsHub.ReportSubmitted.ThankYou"),
		instructionText = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.Report.OtherActionsHeader"),
		muteText = RobloxTranslator:FormatByKey("Feature.SettingsHub.ReportSubmitted.MutePlayer", {
			Player = self.userFullName,
		}),
		blockText = RobloxTranslator:FormatByKey("Feature.SettingsHub.ReportSubmitted.BlockPlayer", {
			Player = self.userFullName,
		}),
		doneText = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.Report.Done"),
		showVoiceMuting = self.props.isVoiceReport,
		isVoiceMuted = muteFlipped or self.state.targetInitiallyVoiceMuted,
		isBlocked = blockFlipped or self.state.targetInitiallyBlocked,
		onMuteCheckboxActivated = self.onMuteCheckboxActivated,
		onBlockCheckboxActivated = self.onBlockCheckboxActivated,
		onDoneActivated = self.onActionSelectionDoneActivated,
		uiScale = uiScale,
		ZIndex = self.props.ZIndex,
	})

	local element2 = Roact.createElement(ReportActionAreYouSure, {
		mutedTitleText = RobloxTranslator:FormatByKey("Feature.SettingsHub.ReportSubmitted.MutePlayer", {
			Player = self.userFullName,
		}),
		blockedTitleText = RobloxTranslator:FormatByKey("Feature.SettingsHub.ReportSubmitted.BlockPlayer", {
			Player = self.userFullName,
		}),
		mutedAndBlockedTitleText = RobloxTranslator:FormatByKey(
			"Feature.SettingsHub.ReportSubmitted.Label.MuteAndBlockPlayer",
			{ DisplayName = self.userFullName }
		),
		mutedSubtitleText = RobloxTranslator:FormatByKey("Feature.SettingsHub.ReportSubmitted.MutedSubtitleText", {
			Player = self.userFullName,
		}),
		blockedSubtitleText = RobloxTranslator:FormatByKey("Feature.SettingsHub.ReportSubmitted.BlockedSubtitleText", {
			Player = self.userFullName,
		}),
		mutedAndBlockedSubtitleText = RobloxTranslator:FormatByKey(
			"Feature.SettingsHub.ReportSubmitted.Label.MuteAndBlockWarning",
			{ Player = self.userFullName }
		),
		cancelText = RobloxTranslator:FormatByKey("InGame.InspectMenu.Action.Cancel"),
		confirmText = RobloxTranslator:FormatByKey("InGame.InspectMenu.Action.Confirm"),
		isMuted = self.state.muteFlipped,
		isBlocked = self.state.blockFlipped,
		onCancelActivated = self.onYesOrNoCancel,
		onConfirmActivated = self.onYesOrNoConfirmation,
		uiScale = uiScale,
		ZIndex = self.props.ZIndex,
	})

	local content

	if currentPage == result.SelectActions then
		content = element
	elseif currentPage == result.ConfirmAction then
		content = element2
	end

	return content
end

function ReportConfirmationContainer:render()
	if FFlagCoreUiMigrateUIBloxToFoundation then
		return self:renderContent()
	end
	return withStyle(function(_)
		return self:renderContent()
	end)
end

return ReportConfirmationContainer