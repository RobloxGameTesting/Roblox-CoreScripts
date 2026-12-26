local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local ContextActionService = game:GetService("ContextActionService")

local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local utils = GameInvite.utils

local gameInviteModalType = require(GameInvite.gameInviteModalType)
local Cryo = require(parent.Cryo)

local GameInviteAnalyticsManager = require(GameInvite.analytics.GameInviteAnalyticsManager)
local getCustomizedInvitePromptParams = require(utils.getCustomizedInvitePromptParams)
local getCanSendAndCanCustomizeInvites = require(utils.getCanSendAndCanCustomizeInvites)
local isTriggerDDI = require(utils.gameInviteModalHelper).isTriggerDDI
local isTriggerGameMenu = require(utils.gameInviteModalHelper).isTriggerGameMenu
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local FFlagGameInviteInExpUserListExposure = require(GameInvite.Flags.FFlagGameInviteInExpUserListExposure)
local FStringGameInviteInExpIxpLayer = require(GameInvite.Flags.FStringGameInviteInExpIxpLayer)
local isGameInviteJoinForPioneerEnabled = require(parent.NotificationsCommon).isGameInviteJoinForPioneerEnabled

game:DefineFastFlag("GameInviteModalAnalyticsEmptyEventContextFix", false)
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu

local inviteFriendsClaimedBesideSideSheet = false

local class = ({})
class.__index = class

function class.new()
	return setmetatable({}, class)
end

class.ToggleGameInviteModalEvent = Instance.new("BindableEvent")
class.isModalOpen = false
class.openTrigger = nil
class.customParams = nil
class.placeId = nil
class.openSession = 0

local function openDeveloperInviteModalNonBlocking(object, data, p)
	local openSession = object.openSession
	object.customParams = nil
	object.ToggleGameInviteModalEvent:Fire(true, false, data)

	ContextActionService:BindCoreAction(
		"hideGameInviteModal",
		function(_, userInputState)
			if userInputState == Enum.UserInputState.Begin then
				object:closeModal()
			end
		end,
		false,
		Enum.KeyCode.ButtonB,
		Enum.KeyCode.Backspace
	)

	task.spawn(function()
		local customizedInvitePromptParams = getCustomizedInvitePromptParams(
			p,
			data.trigger,
			getCanSendAndCanCustomizeInvites
		)

		if not object.isModalOpen or object.openSession ~= openSession then
			return
		end

		object.customParams = customizedInvitePromptParams

		if not customizedInvitePromptParams then
			object:closeModal()
			return
		end

		local is_launch_data_provided = customizedInvitePromptParams.launchData ~= nil
			and customizedInvitePromptParams.launchData ~= ""
		local is_prompt_customized = customizedInvitePromptParams.promptMessage ~= nil
			and customizedInvitePromptParams.promptMessage ~= ""
		local is_invite_message_id_provided = customizedInvitePromptParams.inviteMessageId ~= nil
			and customizedInvitePromptParams.inviteMessageId ~= ""

		if is_launch_data_provided or is_prompt_customized or is_invite_message_id_provided then
			object.ToggleGameInviteModalEvent:Fire(
				true,
				false,
				Cryo.Dictionary.join(data, customizedInvitePromptParams)
			)
		end

		GameInviteAnalyticsManager:sendGameInviteModalEvent(data.trigger, {
			action_type = GameInviteAnalyticsManager.ActionType.ModalOpen,
			is_launch_data_provided = is_launch_data_provided,
			is_prompt_customized = is_prompt_customized,
			is_invite_message_id_provided = is_invite_message_id_provided,
			place_id = data.rootPlaceId,
		})
	end)
end

function class:openModal(data, p)
	if not self.isModalOpen then
		self.isModalOpen = true
		if FFlagKeepSideSheetOpenBesideMenu then
			inviteFriendsClaimedBesideSideSheet = require(GameInvite.utils.inviteFriendsBesideSideSheet).isInviteFriendsClaimedBesideSideSheet()
		end
		self.openSession += 1
		self.openTrigger = data.trigger

		self.placeId = data.rootPlaceId or tostring(game.PlaceId)

		if isTriggerDDI(data.trigger) then
			openDeveloperInviteModalNonBlocking(self, data, p)
			return
		end

		local is_launch_data_provided = false
		local is_prompt_customized = false
		local is_invite_message_id_provided = false

		if isTriggerDDI(data.trigger) then
			self.ToggleGameInviteModalEvent:Fire(true, true, data)

			local customizedInvitePromptParams = getCustomizedInvitePromptParams(
				p,
				data.trigger,
				getCanSendAndCanCustomizeInvites
			)
			self.customParams = customizedInvitePromptParams
			if customizedInvitePromptParams then
				is_launch_data_provided = customizedInvitePromptParams.launchData ~= nil
					and customizedInvitePromptParams.launchData ~= ""
				is_prompt_customized = customizedInvitePromptParams.promptMessage ~= nil
					and customizedInvitePromptParams.promptMessage ~= ""
				is_invite_message_id_provided = customizedInvitePromptParams.inviteMessageId ~= nil
					and customizedInvitePromptParams.inviteMessageId ~= ""

				self.ToggleGameInviteModalEvent:Fire(
					true,
					false,
					Cryo.Dictionary.join(data, customizedInvitePromptParams)
				)
				if game:GetFastFlag("GameInviteModalAnalyticsEmptyEventContextFix") then
					GameInviteAnalyticsManager:sendGameInviteModalEvent(data.trigger, {
						action_type = GameInviteAnalyticsManager.ActionType.ModalOpen,
						is_launch_data_provided = is_launch_data_provided,
						is_prompt_customized = is_prompt_customized,
						is_invite_message_id_provided = is_invite_message_id_provided,
						place_id = data.rootPlaceId,
						hideCloseButton = data.hideCloseButton,
					})
				end
			else
				self:closeModal()
			end
		else
			self.ToggleGameInviteModalEvent:Fire(true, false, data)

			if
				FFlagGameInviteInExpUserListExposure
				and isTriggerGameMenu(data.trigger)
				and not isGameInviteJoinForPioneerEnabled
			then
				IXPServiceWrapper:LogFlagLinkedUserLayerExposure(FStringGameInviteInExpIxpLayer)
			end

			if game:GetFastFlag("GameInviteModalAnalyticsEmptyEventContextFix") then
				GameInviteAnalyticsManager:sendGameInviteModalEvent(data.trigger, {
					action_type = GameInviteAnalyticsManager.ActionType.ModalOpen,
					is_launch_data_provided = is_launch_data_provided,
					is_prompt_customized = is_prompt_customized,
					is_invite_message_id_provided = is_invite_message_id_provided,
					place_id = data.rootPlaceId,
				})
			end
		end

		if not game:GetFastFlag("GameInviteModalAnalyticsEmptyEventContextFix") then
			GameInviteAnalyticsManager:sendGameInviteModalEvent(data.trigger, {
				action_type = GameInviteAnalyticsManager.ActionType.ModalOpen,
				is_launch_data_provided = is_launch_data_provided,
				is_prompt_customized = is_prompt_customized,
				is_invite_message_id_provided = is_invite_message_id_provided,
				place_id = data.rootPlaceId,
			})
		end

		ContextActionService:BindCoreAction(
			"hideGameInviteModal",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					self:closeModal()
				end
			end,
			false,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.Backspace
		)
	elseif isTriggerDDI(data.trigger) then
		self:invokeGameInvitePromptClosed()
	end
end

function class:closeModal(max_recipient_row_number: number?)
	if self.isModalOpen then
		local is_launch_data_provided = false
		local is_prompt_customized = false
		local is_invite_message_id_provided = false

		if isTriggerDDI(self.openTrigger) then
			if self.customParams then
				is_launch_data_provided = self.customParams.launchData ~= nil and self.customParams.launchData ~= ""
				is_prompt_customized = self.customParams.promptMessage ~= nil and self.customParams.promptMessage ~= ""
				is_invite_message_id_provided = self.customParams.inviteMessageId ~= nil
					and self.customParams.inviteMessageId ~= ""
			end

			self:invokeGameInvitePromptClosed()
		end

		GameInviteAnalyticsManager:sendGameInviteModalEvent(self.openTrigger, {
			action_type = GameInviteAnalyticsManager.ActionType.ModalClose,
			is_launch_data_provided = is_launch_data_provided,
			is_prompt_customized = is_prompt_customized,
			is_invite_message_id_provided = is_invite_message_id_provided,
			max_recipient_row_number = max_recipient_row_number,
			place_id = self.placeId,
		})

		ContextActionService:UnbindCoreAction("hideGameInviteModal")
		self.isModalOpen = false
		self.openSession += 1
		self.openTrigger = nil
		self.placeId = nil

		if FFlagKeepSideSheetOpenBesideMenu then
			local previousInviteFriendsClaimedBesideSideSheet = inviteFriendsClaimedBesideSideSheet
			inviteFriendsClaimedBesideSideSheet = false
			local inviteFriendsBesideSideSheet = require(GameInvite.utils.inviteFriendsBesideSideSheet)
			if previousInviteFriendsClaimedBesideSideSheet then
				inviteFriendsBesideSideSheet.releaseInviteFriendsBesideSideSheet()
			else
				inviteFriendsBesideSideSheet.dropInviteFriendsClaimBesideSideSheet()
			end
		end
	end
	self.ToggleGameInviteModalEvent:Fire(false)
end

function class:closeModalKeepingSideSheet()
	if self.isModalOpen and FFlagKeepSideSheetOpenBesideMenu then
		require(GameInvite.utils.inviteFriendsBesideSideSheet).dropInviteFriendsClaimBesideSideSheet()
	end
	self:closeModal()
end

function class:isGameModalOpen()
	return self.isModalOpen
end

function class:invokeGameInvitePromptClosed()
	if SocialService and Players.LocalPlayer then
		SocialService:InvokeGameInvitePromptClosed(Players.LocalPlayer, {})
	end
end

return class.new()