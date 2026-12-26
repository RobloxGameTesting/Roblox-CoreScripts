local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CorePackages = game:GetService("CorePackages")

local PerfUtils = require(RobloxGui.Modules.Common.PerfUtils)
local Utility = require(RobloxGui.Modules.Settings.Utility)
local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol)
local DeepLinkSource = LinkingProtocol.Enums.DeepLinkSource
local linkingProtocol = LinkingProtocol.LinkingProtocol
local Theme = require(RobloxGui.Modules.Settings.Theme)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
local FFlagResponsiveUnitsDeprecateTenFoot = require(CorePackages.Workspace.Packages.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot
local v = require(RobloxGui.Modules.TenFootInterface):IsEnabled() and not FFlagResponsiveUnitsDeprecateTenFoot

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local GetFFlagEnableInGameMenuDurationLogger = require(RobloxGui.Modules.Common.Flags.GetFFlagEnableInGameMenuDurationLogger)
local collectAnalyticsForSystemMenu = settings():GetFFlag("CollectAnalyticsForSystemMenu")

local GetDefaultQualityLevel = require(CorePackages.Workspace.Packages.AppCommonLib).GetDefaultQualityLevel

local Constants
if collectAnalyticsForSystemMenu then
	Constants = require(
		RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
	)
end

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.playsessionid = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		newPage.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	function newPage.LeaveFunc()
		if GetFFlagEnableInGameMenuDurationLogger() then
			PerfUtils.leavingGame()
		end
		GuiService.SelectedCoreObject = nil

		if collectAnalyticsForSystemMenu then
			RbxAnalyticsService:SetRBXEventStream(
				Constants.AnalyticsTargetName,
				Constants.AnalyticsInGameMenuName,
				Constants.AnalyticsLeaveGameName,
				{
					confirmed = Constants.AnalyticsConfirmedName,
					universeid = tostring(game.GameId),
					source = Constants.AnalyticsLeaveToHomeSource,
					playsessionid = newPage.playsessionid,
				}
			)
		end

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
	function newPage.DontLeaveFunc(p)
		if newPage.HubRef then
			newPage.HubRef:PopMenu(p, true)
		end

		if collectAnalyticsForSystemMenu then
			RbxAnalyticsService:SetRBXEventStream(
				Constants.AnalyticsTargetName,
				Constants.AnalyticsInGameMenuName,
				Constants.AnalyticsLeaveGameName,
				{
					confirmed = Constants.AnalyticsCancelledName,
					universeid = tostring(game.GameId),
					source = Constants.AnalyticsLeaveToHomeSource,
					playsessionid = newPage.playsessionid,
				}
			)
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
	function newPage.DontLeaveFromButton(props)
		newPage.DontLeaveFunc(props)
	end

	newPage.TabHeader = nil

	newPage.Page.Name = "LeaveGameToHomePage"
	newPage.ShouldShowBottomBar = false
	newPage.ShouldShowHubBar = false

	local text = RobloxTranslator:FormatByKey(
		if collectAnalyticsForSystemMenu then Constants.ConfirmLeaveGameLocalizedKey else "CoreScripts.InGameMenu.Prompt.ConfirmLeaveGame"
	)

	local textLabel = Create("TextLabel")(
		{
			Name = "LeaveGameText",
			Text = text,
			Font = Theme.font(Enum.Font.SourceSansBold, "Confirmation"),
			FontSize = Theme.fontSize(Enum.FontSize.Size36, "Confirmation"),
			TextColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 200),
			TextWrapped = true,
			ZIndex = 2,
			Parent = newPage.Page,
			Position = v and UDim2.new(0, 0, 0, 100) or UDim2.new(0, 0, 0, 0),
		}
	)
	local frame = Create("Frame")(
		{
			Name = "LeaveButtonContainer",
			Parent = textLabel,
			Size = UDim2.new(1, 0, 0, 400),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 1, 0),
		}
	)
	Create("UIGridLayout")(
		{
			Name = "LeavetButtonsLayout",
			CellSize = v and UDim2.new(0, 300, 0, 80) or UDim2.new(0, 200, 0, 50),
			CellPadding = UDim2.new(0, 20, 0, 20),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Parent = frame,
		}
	)
	if Utility:IsSmallTouchScreen() then
		textLabel.FontSize = Enum.FontSize.Size24
		textLabel.Size = UDim2.new(1, 0, 0, 100)
	elseif v then
		textLabel.FontSize = Enum.FontSize.Size48
	end

	newPage.LeaveGameButton = Utility:MakeStyledButton("LeaveGame", "Leave", nil, newPage.LeaveFunc)
	newPage.LeaveGameButton.NextSelectionRight = nil
	newPage.LeaveGameButton.Parent = frame

	local styledButton = Utility:MakeStyledButton(
		"DontLeaveGame",
		RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.DontLeaveButton"),
		nil,
		newPage.DontLeaveFromButton
	)
	styledButton.NextSelectionLeft = nil
	styledButton.Parent = frame

	newPage.Page.Size = UDim2.new(1, 0, 0, styledButton.AbsolutePosition.Y + styledButton.AbsoluteSize.Y)

	return newPage
end

local newPage = Initialize()

newPage.Displayed.Event:connect(function()
	GuiService.SelectedCoreObject = newPage.LeaveGameButton
	ContextActionService:BindCoreAction(
		"LeaveGameCancelAction",
		newPage.DontLeaveFromHotkey,
		false,
		Enum.KeyCode.ButtonB
	)
end)

newPage.Hidden.Event:connect(function()
	ContextActionService:UnbindCoreAction("LeaveGameCancelAction")
end)

return newPage