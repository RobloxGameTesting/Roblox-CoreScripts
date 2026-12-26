local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GuiService = game:GetService("GuiService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local Constants = require(RobloxGui.Modules.VoiceChat.Constants)

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Button = UIBlox.App.Button.Button
local ButtonStack = UIBlox.App.Button.ButtonStack
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useStyle = UIBlox.Core.Style.useStyle
local PhoneLegalDisclaimer = require(CorePackages.Workspace.Packages.PhoneUpsell).PhoneLegalDisclaimer
local InExperienceProviderContainer = require(CorePackages.Workspace.Packages.InExperienceContainer).InExperienceProviderContainer

local postPhoneUpsellDisplayed = require(CorePackages.Workspace.Packages.PhoneUpsell).Http.Requests.PostPhoneUpsellDisplayed
local PhoneUpsellController = require(CorePackages.Workspace.Packages.PhoneUpsell).PhoneUpsellController
local Constants2 = require(CorePackages.Workspace.Packages.PhoneUpsell).Constants
local RoactNetworking = require(CorePackages.Workspace.Packages.RoactServiceTags).RoactNetworking
local useAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy).useAppPolicy
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization
local useRoactService = require(CorePackages.Workspace.Packages.RobloxAppHooks).useRoactService
local useInputType = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.useInputType
local InputTypeConstants = require(CorePackages.Workspace.Packages.InputType).InputTypeConstants
local ReactUtils = require(CorePackages.Packages.ReactUtils)
local useEventConnection = ReactUtils.useEventConnection
local getPlatformTarget = require(CorePackages.Workspace.Packages.Analytics).getPlatformTarget
local EventStreamConstants = require(CorePackages.Workspace.Packages.AuthAnalytics).EventStreamConstants
local leaveGame = require(RobloxGui.Modules.Settings.leaveGame)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local GetFFlagDisablePVUpsellDataConsent = SharedFlags.GetFFlagDisablePVUpsellDataConsent

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local GetFFlagAddMorePhoneUpsellEvents = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagAddMorePhoneUpsellEvents

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")

local ResourcesConstants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)

local _ = {
	Incomplete = "Incomplete",
	Completed = "Completed",
	CompletedAndClosed = "CompletedAndClosed",
}

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.playsessionid = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		newPage.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	function newPage.DontLeaveFunc(p)
		if newPage.HubRef then
			newPage.HubRef:PopMenu(p, true)
		end

		RbxAnalyticsService:SetRBXEventStream(
			ResourcesConstants.AnalyticsTargetName,
			ResourcesConstants.AnalyticsInGameMenuName,
			ResourcesConstants.AnalyticsLeaveGameName,
			{
				confirmed = ResourcesConstants.AnalyticsCancelledName,
				universeid = tostring(game.GameId),
				source = ResourcesConstants.AnalyticsLeaveGameSource,
				playsessionid = newPage.playsessionid,
			}
		)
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
	function newPage.DontLeaveFromButton(props)
		newPage.DontLeaveFunc(props)
	end

	newPage.TabHeader = nil

	newPage.Page.Name = "LeaveGameUpsellPage"
	newPage.ShouldShowBottomBar = false
	newPage.ShouldShowHubBar = false
	newPage.DisableTopPadding = true

	function newPage.UpsellComponent(props)
		local upsellType = newPage.upsellType
		local style = useStyle()
		local localization = useLocalization({
			headerKey = upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat
				and "Feature.VerificationUpsell.Heading.UnlockVoiceChat"
				or "Feature.VerificationUpsell.Heading.DontLoseAccess",

			bodyKey = upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat
				and "Feature.VerificationUpsell.Description.UnlockVoiceChatBody"
				or "Feature.VerificationUpsell.Description.RecoverAccountEasily",
			voiceConsent = "Feature.VerificationUpsell.Description.VoiceLegalConsent2",
			voiceDisclaimer = "Feature.VerificationUpsell.Description.VoiceLegalDisclaimer2",
			button = "Feature.VerificationUpsell.Action.AddPhoneNumber",
			termsOfUse = "Feature.VerificationUpsell.Action.SMSTerms",
			privacyPolicy = "Feature.VerificationUpsell.Action.Privacy",
		})

		localization.voiceDisclaimer = localization.voiceDisclaimer:gsub("{buttonText}", localization.button)
		local showLegalTextCheckbox = useAppPolicy(function(p)
			return upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat and p.RequireExplicitVoiceConsent()
		end)
		local legalTextChecked, setLegalTextChecked = React.useState(false)

		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
		}, {
			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 12),
			}),
			Header = React.createElement(StyledTextLabel, {
				text = localization.headerKey,
				fontStyle = style.Font.Header2,
				colorStyle = style.Theme.TextEmphasis,
				layoutOrder = 1,
			}),
			Body = React.createElement(StyledTextLabel, {
				text = localization.bodyKey,
				textWrapped = true,
				size = UDim2.new(1, 0, 0, 0),
				automaticSize = Enum.AutomaticSize.Y,
				fontStyle = style.Font.Body,
				lineHeight = 1.1,
				colorStyle = style.Theme.TextDefault,
				layoutOrder = 2,
			}),
			Button = React.createElement(Button, {
				buttonType = ButtonType.Secondary,
				size = UDim2.new(1, 0, 0, style.Tokens.Size.Size_1200),
				layoutOrder = 3,
				text = localization.button,
				onActivated = function()
					newPage.HubRef:SetVisibility(false, true)
					if GetFFlagAddMorePhoneUpsellEvents() then
						RbxAnalyticsService:SendEventDeferred(
							getPlatformTarget(),
							"verificationUpsell",
							"modalAction",
							{
								origin = props.origin,
								btn = EventStreamConstants.Button.Continue,
								section = props.section,
							}
						)
					end
					PhoneUpsellController.openPhoneUpsell({
						origin = props.origin,
						eventContext = "verificationUpsell",
						onSuccessBeforeToast = function()
							default:DisablePhoneVerificationUpsell()
							props.onUpsellComplete()
							newPage.HubRef:SetVisibility(true, false)
							newPage.HubRef:SwitchToPage(newPage.HubRef.LeaveGameUpsellPage, true)
						end,
						onSuccess = function()
							if upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat then
								default:EnableVoice()
								props.setVoiceEnabled(true)
							end
						end,
					})
				end,
				isDisabled = showLegalTextCheckbox and not legalTextChecked,
			}),
			PhoneLegalDisclaimer = if not GetFFlagDisablePVUpsellDataConsent()
				then React.createElement(PhoneLegalDisclaimer, {
					legalText =
						if showLegalTextCheckbox then localization.voiceConsent else localization.voiceDisclaimer,
					termsOfUse = localization.termsOfUse,
					privacyPolicy = localization.privacyPolicy,
					showLegalText = upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat,
					showLegalButtons = true,
					showLegalTextCheckbox = showLegalTextCheckbox,
					legalTextChecked = legalTextChecked,
					setLegalTextChecked = function()
						setLegalTextChecked(not legalTextChecked)
					end,
					onTermsOfUseClick = function()
						if GetFFlagAddMorePhoneUpsellEvents() then
							RbxAnalyticsService:SendEventDeferred(
								getPlatformTarget(),
								"verificationUpsell",
								"modalAction",
								{ origin = props.origin, field = "termsOfService", section = props.section }
							)
						end
						props.showWebpage(Constants2.TERMS_OF_SERVICE_URL)
					end,
					onPrivacyPolicyClick = function()
						if GetFFlagAddMorePhoneUpsellEvents() then
							RbxAnalyticsService:SendEventDeferred(
								getPlatformTarget(),
								"verificationUpsell",
								"modalAction",
								{ origin = props.origin, field = "privacyPolicy", section = props.section }
							)
						end
						props.showWebpage(Constants2.PRIVACY_POLICY_URL)
					end,
					LayoutOrder = 4,
				})
				else nil,
		})
	end

	function newPage.LeaveGameComponent(props)
		local style = useStyle()
		local localization = useLocalization({
			confirmLeave = "Feature.VerificationUpsell.Action.ConfirmLeave",
			dontLeave = "Feature.VerificationUpsell.Action.DontLeave",
			returnWithVoice = "Feature.VerificationUpsell.Action.ReturnWithVoice",
		})
		local state, setState = React.useState("Incomplete")
		local isIncomplete = state == "Incomplete"
		local upsellType = newPage.upsellType
		local origin = upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat and "exitConfirmationScreenVoice"
			or "exitConfirmationScreenSecurity"

		local section = if GetFFlagAddMorePhoneUpsellEvents()
			then state == "Incomplete" and "entry" or "verifyPhoneSuccess"
			else nil

		local ref = React.useRef(nil)
		local voiceEnabled, setVoiceEnabled = React.useState(false)

		local roactService = useRoactService(RoactNetworking)

		local inputType = useInputType()

		local function fn()
			if inputType ~= InputTypeConstants.Touch then
				GuiService.SelectedCoreObject = ref.current
			end
			ContextActionService:BindCoreAction(
				"LeaveGameCancelAction",
				newPage.DontLeaveFromHotkey,
				false,
				Enum.KeyCode.ButtonB
			)

			if not newPage.postSent then
				local result = postPhoneUpsellDisplayed(
					roactService,
					Constants.EXIT_CONFIRMATION_PHONE_UPSELL_IXP_LAYER,
					os.time(),
					true,
					true
				)
				result:catch(function(_) end)

				if GetFFlagAddMorePhoneUpsellEvents() then
					RbxAnalyticsService:SendEventDeferred(getPlatformTarget(), "verificationUpsell", "modalAction", {
						origin = props.origin,
						aType = EventStreamConstants.ActionType.Shown,
						section = props.section,
					})
				end
				newPage.postSent = true
			end
		end

		local function fn2()
			ContextActionService:UnbindCoreAction("LeaveGameCancelAction")
			if state == "Completed" then
				setState("CompletedAndClosed")
			end
		end

		useEventConnection(newPage.Displayed.Event, fn)
		useEventConnection(newPage.Hidden.Event, fn2)

		local yOffset = if RobloxGui.AbsoluteSize.Y < 500 or RobloxGui.AbsoluteSize.X < 500 then 0 else 200

		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			Position = UDim2.new(0, 0, 0, yOffset),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			LeaveGame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
			}, {
				ListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, style.Tokens.Size.Size_600),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				LeaveGameButtons = React.createElement(ButtonStack, {
					buttons = {
						{
							buttonType = ButtonType.PrimarySystem,
							isDefaultChild = true,
							props = {
								layoutOrder = 1,
								text = localization.confirmLeave,
								onActivated = function()
									if
										not voiceEnabled
										and (state == "Completed" or state == "CompletedAndClosed")
										and upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat
									then
										default:EnableVoice()
										setVoiceEnabled(true)
									end
									if GetFFlagAddMorePhoneUpsellEvents() then
										RbxAnalyticsService:SendEventDeferred(
											getPlatformTarget(),
											"verificationUpsell",
											"formInteraction",
											{ origin = origin, btn = "confirmLeave", section = section }
										)
									end
									leaveGame(false)
								end,
								buttonRef = ref,
							},
						},
						{
							buttonType = ButtonType.Secondary,
							props = {
								layoutOrder = 2,
								text = if state == "Completed" and upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat
									then localization.returnWithVoice
									else localization.dontLeave,
								onActivated = function()
									if GetFFlagAddMorePhoneUpsellEvents() then
										if
											state == "Completed"
											and upsellType == Constants.PHONE_UPSELL_VALUE_PROP.VoiceChat
										then
											RbxAnalyticsService:SendEventDeferred(
												getPlatformTarget(),
												"verificationUpsell",
												"formInteraction",
												{ origin = origin, btn = "returnWithVoice", section = section }
											)
										elseif state == "Incomplete" then
											RbxAnalyticsService:SendEventDeferred(
												getPlatformTarget(),
												"verificationUpsell",
												"modalAction",
												{
													origin = origin,
													aType = EventStreamConstants.ActionType.Dismiss,
													section = section,
												}
											)
										end
									end
									newPage.DontLeaveFromButton()
								end,
							},
						},
					},
					buttonHeight = style.Tokens.Size.Size_1200,
					disableGamepadRefs = true,
					isRoactGamepadEnabled = false,
				}),
			}),
			TopSpacer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, style.Tokens.Size.Size_600),
			}),
			UpsellComponents = if isIncomplete
				then React.createElement(React.Fragment, {}, {
					Divider = React.createElement("Frame", {
						LayoutOrder = 3,
						BackgroundColor3 = style.Tokens.Color.Stroke.Emphasis.Color3,
						BackgroundTransparency = style.Tokens.Color.Stroke.Emphasis.Transparency,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 1),
					}),
					BottomSpacer = React.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 4,
						Size = UDim2.new(1, 0, 0, style.Tokens.Size.Size_600),
					}),
					Upsell = React.createElement(newPage.UpsellComponent, {
						origin = origin,
						section = section,
						LayoutOrder = 5,
						showWebpage = props.showWebpage,
						onUpsellComplete = function()
							setState("Completed")
						end,
						setVoiceEnabled = setVoiceEnabled,
					}),
				})
				else nil,
		})
	end

	local element = React.createElement(
		InExperienceProviderContainer,
		{},
		React.createElement(newPage.LeaveGameComponent, { showWebpage = function() end }, {})
	)

	newPage.handle = Roact.mount(element, newPage.Page, "LeaveGameUpsell")

	newPage.Page.Size = UDim2.new(1, 0, 0, 0)
	newPage.Page.AutomaticSize = Enum.AutomaticSize.Y

	return newPage
end

local LeaveGameUpsell = Initialize()

function LeaveGameUpsell:SetUpsellProp(upsellType)
	if upsellType == Constants.PHONE_UPSELL_VALUE_PROP.None then
		return
	end

	self.upsellType = upsellType
	self.handle = Roact.update(
		self.handle,
		React.createElement(
			InExperienceProviderContainer,
			{},
			React.createElement(self.LeaveGameComponent, { showWebpage = function() end }, {})
		)
	)
end

return LeaveGameUpsell