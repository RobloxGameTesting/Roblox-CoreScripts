local _ = {
	EventContext = "educational_popup",
	ConfirmName = "educational_confirmed",
	CancelName = "educational_close_app",
	DismissName = "educational_dismiss_prompt",
}

local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local SharedFlags = CorePackages.Workspace.Packages.SharedFlags
local GetFFlagGateEducationalPopupVisibilityViaGUAC = require(SharedFlags).GetFFlagGateEducationalPopupVisibilityViaGUAC

local InExperienceCapabilities = require(CorePackages.Workspace.Packages.InExperienceCapabilities).InExperienceCapabilities
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagSurvBloxEventTypeEnabled = require(SharedFlags).FFlagSurvBloxEventTypeEnabled
local toggleSideSheet
if isSideSheetEnabled then
	toggleSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet).toggleSideSheet
end

local notificationTypeList = GuiService:GetNotificationTypeList()
local Roact = require(CorePackages.Packages.Roact)
local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local linkingProtocol = LinkingProtocol.LinkingProtocol
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local SendAnalytics = require(RobloxGui.Modules.InGameMenu.Utility.SendAnalytics)
local UserLocalStore = require(RobloxGui.Modules.InGameMenu.Utility.UserLocalStore)
local GetDefaultQualityLevel = require(CorePackages.Workspace.Packages.AppCommonLib).GetDefaultQualityLevel
local SurveyEventPublisher = require(CorePackages.Workspace.Packages.OnPlatformSurveys.SurveyEventPublisher)
local WebViewEventType = require(CorePackages.Workspace.Packages.OnPlatformSurveys.WebViewEventType)
local MessageBus = require(CorePackages.Workspace.Packages.MessageBus).MessageBus

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local UIBlox = InGameMenuDependencies.UIBlox
local Images = UIBlox.App.ImageSet.Images
local EducationalModal = UIBlox.App.Dialog.Modal.EducationalModal

local renderWithCoreScriptsStyleProvider = require(RobloxGui.Modules.Common.renderWithCoreScriptsStyleProvider)

local result

local Constants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)

local GetFIntEducationalPopupDisplayMaxCount = require(RobloxGui.Modules.Flags.GetFIntEducationalPopupDisplayMaxCount)

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()

	function newPage.LeaveAppFunc(flag)
		GuiService.SelectedCoreObject = nil

		SendAnalytics("educational_popup", "educational_close_app", {
			source = flag and "Native" or "Button",
		})

		for _ = 1, 2 do
			RunService.RenderStepped:wait()
		end

		settings().Rendering.QualityLevel = GetDefaultQualityLevel()

		GuiService:BroadcastNotification("", notificationTypeList.NATIVE_EXIT)
	end
	function newPage.LeaveGameFunc(flag)
		GuiService.SelectedCoreObject = nil

		SendAnalytics("educational_popup", "educational_confirmed", {
			source = flag and "Gamepad" or "Button",
		})

		if linkingProtocol.default:isInternalDlicEnabled() then
			local internalDlic = linkingProtocol.default:createInternalDlic(
				"roblox://navigation/home",
				DeepLinkSource.LuaInternal
			)
			linkingProtocol.default:detectDeeplinkIntent(internalDlic)
		else
			linkingProtocol.default:detectURL("roblox://navigation/home")
		end

		for _ = 1, 2 do
			RunService.RenderStepped:wait()
		end

		game:Shutdown()

		settings().Rendering.QualityLevel = GetDefaultQualityLevel()
	end
	function newPage.LeaveGameFromHotkey(_, userInputState, input)
		if userInputState == Enum.UserInputState.Begin then
			local isGamepad1 = input.UserInputType == Enum.UserInputType.Gamepad1
				or input.UserInputType == Enum.UserInputType.Gamepad2
				or input.UserInputType == Enum.UserInputType.Gamepad3
				or input.UserInputType == Enum.UserInputType.Gamepad4

			newPage.LeaveGameFunc(isGamepad1)
		end
	end
	function newPage.DontLeaveFunc(p)
		result.dismissedFrom = p and "Gamepad" or "Button"

		if newPage.HubRef then
			newPage.HubRef:PopMenu(p, true)
		end
	end
	function newPage.DontLeaveFromHotkey(_, userInputState, input)
		if userInputState == Enum.UserInputState.Begin then
			local isGamepad1 = input.UserInputType == Enum.UserInputType.Gamepad1
				or input.UserInputType == Enum.UserInputType.Gamepad2
				or input.UserInputType == Enum.UserInputType.Gamepad3
				or input.UserInputType == Enum.UserInputType.Gamepad4

			newPage.DontLeaveFunc(isGamepad1)
		end
	end

	function newPage.DontShowAgain()
		local userLocalStore = UserLocalStore.new()
		userLocalStore:SetItem("NativeCloseLuaPromptDisplayCount", tostring(math.huge))
		userLocalStore:Flush()
	end

	function newPage.ShouldShow(): boolean
		local userLocalStore = UserLocalStore.new()
		local nativeCloseLuaPromptDisplayCount = tonumber(userLocalStore:GetItem("NativeCloseLuaPromptDisplayCount"))
		if GetFIntEducationalPopupDisplayMaxCount() < nativeCloseLuaPromptDisplayCount then
			return false
		end
		userLocalStore:SetItem("NativeCloseLuaPromptDisplayCount", tostring(nativeCloseLuaPromptDisplayCount + 1))
		userLocalStore:Flush()
		return true
	end

	newPage.TabHeader = nil

	newPage.Page.Name = "ExitModalPage"
	newPage.ShouldShowBottomBar = false
	newPage.ShouldShowHubBar = false
	newPage.IsPageClipped = false

	newPage.Page.Size = UDim2.new(1, 0, 0, 1)

	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	local function ExitModal()
		localization:SetLocale(LocalizationService.RobloxLocaleId)
		local v = {
			title = localization:Format("CoreScripts.InGameMenu.ExitModal.Title"),
			subtitle = localization:Format("CoreScripts.InGameMenu.ExitModal.Subtitle"),
			bodyTextOpenMenu = localization:Format("CoreScripts.InGameMenu.ExitModal.BodyTextOpenMenu"),
			bodyTextClickHome = localization:Format("CoreScripts.InGameMenu.ExitModal.BodyTextClickHome"),
			optionDontShow = localization:Format("CoreScripts.InGameMenu.ExitModal.OptionDontShow"),
			actionExit = localization:Format("CoreScripts.InGameMenu.ExitModal.ActionExit"),
			actionHome = localization:Format("CoreScripts.InGameMenu.ExitModal.ActionHome"),
		}
		local list = {
			Roact.createElement(EducationalModal, {
				bodyContents = {
					{
						text = v.bodyTextOpenMenu,
						isSystemMenuIcon = true,
					},
					{
						icon = Images["icons/menu/home_off"],
						text = v.bodyTextClickHome,
					},
				},
				hasDoNotShow = true,
				cancelText = v.actionExit,
				confirmText = v.actionHome,
				doNotShowText = v.optionDontShow,
				titleBackgroundImageProps = {
					image = "rbxasset://textures/ui/LuaApp/graphic/Auth/GridBackground_05202026.jpg",
					imageHeight = 200,
					text = '<font face="GothamBlack" size="42">' .. v.title
						.. '</font><font size="4"><br /></font><br />' .. v.subtitle,
				},
				screenSize = CoreGui.RobloxGui.AbsoluteSize,
				onDismiss = function()
					newPage.DontLeaveFunc(false)
				end,
				onCancel = function(flag)
					if flag then
						newPage.DontShowAgain()
					end
					newPage.LeaveAppFunc(false)
				end,
				onConfirm = function(flag)
					if flag then
						newPage.DontShowAgain()
					end
					newPage.LeaveGameFunc(false)

					if FFlagSurvBloxEventTypeEnabled then
						SurveyEventPublisher.publishSurveyEvent(WebViewEventType.LeaveButtonClick)
					else
						local customProps = { chromeSeenCount = tostring(0) }

						local userId = tostring(Players.LocalPlayer.UserId)
						MessageBus.publish(Constants.OnSurveyEventDescriptor, {
							eventType = Constants.SurveyEventType,
							userId = userId,
							customProps = customProps,
						})
					end
				end,
			}),
		}
		return renderWithCoreScriptsStyleProvider(list)
	end

	local result2 = Roact.mount(ExitModal(), newPage.Page, "ExitModal")

	local flag = false
	local function fn()
		if not flag then
			flag = true
			task.delay(1, function()
				flag = false
				result2 = Roact.update(result2, ExitModal())
			end)
		end
	end
	LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"):Connect(fn)
	CoreGui.RobloxGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fn)

	return newPage
end

result = Initialize()

result.Displayed.Event:connect(function()
	if
		not result.ShouldShow()
		or GetFFlagGateEducationalPopupVisibilityViaGUAC() and not InExperienceCapabilities.canViewEducationalPopup
	then
		result.LeaveAppFunc(true)
	end

	result.dismissedFrom = "Menu"
	ContextActionService:BindCoreAction(
		"LeaveGameAction",
		result.LeaveGameFromHotkey,
		false,
		Enum.KeyCode.ButtonA
	)
	ContextActionService:BindCoreAction(
		"DontLeaveAction",
		result.DontLeaveFromHotkey,
		false,
		Enum.KeyCode.ButtonB
	)

	if isSideSheetEnabled then
		toggleSideSheet(false)
	end
end)

result.Hidden.Event:connect(function()
	if result.dismissedFrom then
		SendAnalytics("educational_popup", "educational_dismiss_prompt", {
			source = result.dismissedFrom,
		})
		result.dismissedFrom = nil
	end

	ContextActionService:UnbindCoreAction("LeaveGameAction")
	ContextActionService:UnbindCoreAction("DontLeaveAction")
end)

return result