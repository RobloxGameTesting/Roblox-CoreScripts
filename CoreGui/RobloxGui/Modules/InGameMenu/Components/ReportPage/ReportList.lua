local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local Cryo = InGameMenuDependencies.Cryo

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Resources.Constants)
local PlayerLabel = require(Package.Components.PlayerLabel)
local Divider = require(Package.Components.Divider)
local BarOnTopScrollingFrame = require(Package.Components.BarOnTopScrollingFrame)
local GameLabel = require(script.Parent.GameLabel)
local ReportButton = require(script.Parent.ReportButton)
local FocusHandler = require(script.Parent.Parent.Connection.FocusHandler)
local ThemedTextLabel = require(Package.Components.ThemedTextLabel)
local withLocalization = require(Package.Localization.withLocalization)

local DsaIllegalContentReporting = require(CorePackages.Workspace.Packages.DsaIllegalContentReporting)
local isShowEUDSAIllegalContentReportingLink = DsaIllegalContentReporting.isShowEUDSAIllegalContentReportingLink

local TrustAndSafety = require(RobloxGui.Modules.TrustAndSafety)

local ReportList = Roact.PureComponent:extend("ReportList")
local GetFFlagIGMGamepadSelectionHistory = require(Package.Flags.GetFFlagIGMGamepadSelectionHistory)

ReportList.validateProps = t.strictInterface({
	placeName = t.string,
	players = t.array(t.union(
		t.instanceIsA("Player"),
		t.strictInterface({
			UserId = t.integer,
			Name = t.string,
		})
	)),
	canCaptureFocus = t.optional(t.boolean),
	currentPage = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.string) or nil,
	currentZone = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.number) or nil,
})

local function sortPlayers(a, b): boolean
	return a.Name:lower() < b.Name:lower()
end

function ReportList:init()
	self.reportGameRef = Roact.createRef()
end

function ReportList:renderListEntries()
	local sorted = Cryo.List.sort(self.props.players, sortPlayers)

	local len = #sorted
	local layoutOrder = 3

	local children = {}

	children.ListLayout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	})

	if GetFFlagIGMGamepadSelectionHistory() then
		children.FocusHandler = Roact.createElement(FocusHandler, {
			isFocused = self.props.canCaptureFocus,
			shouldForgetPreviousSelection = self.props.currentPage == Constants.MainPagePageKey
				or self.props.currentZone == 0,
			didFocus = function(selectedCoreObject)
				GuiService.SelectedCoreObject = selectedCoreObject or self.reportGameRef:getValue()
			end,
		})
	end

	children.GameReport = Roact.createElement(GameLabel, {
		gameId = game.GameId,
		gameName = self.props.placeName,
		LayoutOrder = 1,
		[Roact.Ref] = self.reportGameRef,
		onActivated = function()
			TrustAndSafety.openReportDialogForPlace(Constants.AnalyticsInGameMenuName)
		end,
	}, {
		ReportButton = Roact.createElement(ReportButton, { LayoutOrder = 1 }),
	})

	if #sorted > 0 then
		children["divider_" .. layoutOrder] = Roact.createElement(Divider, {
			LayoutOrder = 2,
			Size = UDim2.new(1, -80, 0, 1),
		})
	end

	for i, v in pairs(sorted) do
		children["player_" .. i] = Roact.createElement(PlayerLabel, {
			username = v.Name,
			userId = v.UserId,
			isOnline = true,
			isSelected = false,
			LayoutOrder = layoutOrder,
			onActivated = function()
				TrustAndSafety.openReportDialogForPlayer(v, Constants.AnalyticsInGameMenuName)
			end,
		}, {
			ReportButton = Roact.createElement(ReportButton, {
				userId = v.UserId,
				userName = v.Name,
				LayoutOrder = 1,
			}),
		})

		layoutOrder += 1

		if i < len then
			children["divider_" .. layoutOrder] = Roact.createElement(Divider, {
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, -80, 0, 1),
			})

			layoutOrder += 1
		end
	end

	return children
end

function ReportList:didUpdate(p, _)
	if not GetFFlagIGMGamepadSelectionHistory() and self.props.canCaptureFocus and not p.canCaptureFocus then
		GuiService.SelectedCoreObject = self.reportGameRef:getValue()
	end
end

function ReportList:render()
	local yOffset = #self.props.players * 71 + 70

	if isShowEUDSAIllegalContentReportingLink() then
		return withLocalization({ DSAFooterText = "CoreScripts.InGameMenu.Report.DSAFooter" })(function(p)
			return Roact.createElement("Frame", {
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, -50),
				BackgroundTransparency = 1,
			}, {
				ScrollingFrame = Roact.createElement(BarOnTopScrollingFrame, {
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(1, 0, 1, -50),
					CanvasSize = UDim2.new(1, 0, 0, yOffset),
				}, self:renderListEntries()),
				EUWarning = Roact.createElement(
					"Frame",
					{
						Size = UDim2.new(1, 0, 0, 50),
						Position = UDim2.new(0, 0, 1, -50),
						BackgroundTransparency = 1,
					},
					{
						Padding = Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, 30),
							PaddingRight = UDim.new(0, 30),
							PaddingTop = UDim.new(0, 20),
						}),
						TextLabel = Roact.createElement(ThemedTextLabel, {
							fontKey = "Footer",
							themeKey = "TextEmphasis",

							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							Size = UDim2.new(1, 0, 1, 0),
							TextWrapped = true,
							Text = p.DSAFooterText,
							TextXAlignment = Enum.TextXAlignment.Center,
						}),
					}
				),
			})
		end)
	end
	return Roact.createElement(BarOnTopScrollingFrame, {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(1, 0, 0, yOffset),
	}, self:renderListEntries())
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local name = data.gameInfo.name

	local canCaptureFocus = data.menuPage == "Report"
		and data.displayOptions.inputType == Constants.InputType.Gamepad
		and not (data.report.dialogOpen or data.report.reportSentOpen or data.respawn.dialogOpen)
		and data.currentZone == 1

	return {
		placeName = name,
		canCaptureFocus = canCaptureFocus,
		currentPage = if GetFFlagIGMGamepadSelectionHistory() then data.menuPage else nil,
		currentZone = if GetFFlagIGMGamepadSelectionHistory() then data.currentZone else nil,
	}
end)(ReportList)