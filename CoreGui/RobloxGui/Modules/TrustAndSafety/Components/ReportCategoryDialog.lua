local ContextActionService = game:GetService("ContextActionService")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local t = require(CorePackages.Packages.t)
local Cryo = require(CorePackages.Packages.Cryo)
local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local Package = script.Parent.Parent
local Dependencies = require(Package.Dependencies)
local FocusHandler = require(Dependencies.FocusHandler)
local playerInterface = require(Dependencies.playerInterface)
local ThemedTextLabel = require(Dependencies.ThemedTextLabel)
local withLocalization = require(Dependencies.withLocalization)

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local withVoiceState = require(RobloxGui.Modules.VoiceChat.VoiceStateContext).withVoiceState
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local GameIcon = require(Dependencies.GameIcon)
local BlockPlayerItem = require(Package.Components.BlockPlayerItem)
local EndReportFlow = require(Package.Actions.EndReportFlow)
local OpenBlockPlayerDialog = require(Package.Actions.OpenBlockPlayerDialog)
local SelectReportCategory = require(Package.Actions.SelectReportCategory)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local SessionUtility = require(Package.Utility.SessionUtility)

local Constants = require(Package.Resources.Constants)
local ModalDialog = require(Package.Components.ModalDialog)
local Assets = require(Package.Resources.Assets)
local GameCell = require(Package.Components.GameCell)
local BarOnTopScrollingFrame = require(Dependencies.BarOnTopScrollingFrame)
local Cell = UIBlox.App.Table.Cell
local Provider = UIBlox.Core.Style.Provider
local withStyle = UIBlox.Core.Style.withStyle
local Colors = UIBlox.App.Style.Colors

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local v = {
	BackgroundDefault = {
		Color = Colors.Flint,
		Transparency = 1,
	},
	BackgroundOnHover = {
		Color = Colors.Graphite,
		Transparency = 0.666,
	},
	BackgroundOnPress = {
		Color = Colors.Graphite,
		Transparency = 0,
	},
}

local function Divider(p)
	return Roact.createElement(
		"Frame",
		Cryo.Dictionary.join(
			{ Size = UDim2.new(1, 0, 0, 1) },
			p,
			{
				BorderSizePixel = 0,
				BackgroundColor3 = Colors.Graphite,
				BackgroundTransparency = 0.5,
				theme = Cryo.None,
			}
		)
	)
end

local function CategoryCellContent(props)
	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 72),
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		ListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		IconFrame = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 68, 1, 0),
			LayoutOrder = 1,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			CustomIcon = props.iconComponent or nil,
			Icon = props.icon and Roact.createElement(ImageSetLabel, {
				BackgroundTransparency = 1,
				Image = props.icon.Image,
				Size = props.icon.Size,
			}),
		}),
		TextFrame = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -68, 1, 0),
			LayoutOrder = 2,
		}, {
			ListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 2),
			}),
			Text = Roact.createElement(ThemedTextLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				themeKey = "TextEmphasis",
				fontKey = "Header2",
				Size = UDim2.new(1, 0, 0, 20),
				Text = props.text,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			SubText = Roact.createElement(ThemedTextLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				fontKey = "CaptionBody",
				themeKey = "TextMuted",
				Size = UDim2.new(1, 0, 0, 14),
				Text = props.subtext,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		}),
	})
end

local function CategoryCell(props)
	return Roact.createElement(Cell, {
		userInteractionEnabled = true,
		onActivated = props.onActivated,
		layoutOrder = props.layoutOrder,
		size = UDim2.new(1, 0, 0, 72),
		head = CategoryCellContent(props),
		tail = Roact.createElement("Frame"),
	})
end

local ReportCategoryDialog = Roact.PureComponent:extend("ReportCategoryDialog")

ReportCategoryDialog.validateProps = t.strictInterface({
	isReportCategoryMenuOpen = t.boolean,
	screenSize = if FFlagTopBarSignalizeScreenSize then nil else t.Vector2,
	inputType = t.optional(t.string),
	reportType = t.optional(t.valueOf(Constants.ReportType)),
	targetPlayer = t.optional(playerInterface),
	closeDialog = t.callback,
	selectReportCategory = t.optional(t.callback),
	playerFocusedFlow = t.boolean,
})

function ReportCategoryDialog:init()
	self.buttonRef = Roact.createRef()

	function self.onCancel()
		self.props.closeDialog()
	end

	if FFlagTopBarSignalizeScreenSize then
		local getViewportSize = Display.GetDisplayStore(false).getViewportSize

		self.disposeScreenSize = Signals.createEffect(function(p)
			self:setState({ screenSize = getViewportSize(p) })
		end)
	end
end

function ReportCategoryDialog:willUnmount()
	if FFlagTopBarSignalizeScreenSize then
		self.disposeScreenSize()
	end
end

function ReportCategoryDialog:renderContents(voiceEnabled, data)
	local _props = self.props
	local children = {
		ListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	local v2 = voiceEnabled

	if voiceEnabled then
		local recentUsersInteractionData = default:getRecentUsersInteractionData()
		if recentUsersInteractionData and not Cryo.isEmpty(recentUsersInteractionData) then
			if self.props.playerFocusedFlow then
				v2 = self.props.targetPlayer
					and recentUsersInteractionData[tostring(self.props.targetPlayer.UserId)] ~= nil
			end
		else
			v2 = false
		end
	end

	if v2 then
		table.insert(
			children,
			Roact.createElement(CategoryCell, {
				text = data.voiceHeader,
				subtext = data.voiceDescription,
				icon = Assets.Images.VoiceChatIcon,
				layoutOrder = #children + 1,

				onActivated = function()
					self.props.selectReportCategory(Constants.Category.Voice)
				end,
			})
		)

		table.insert(
			children,
			Roact.createElement(Divider, {
				LayoutOrder = #children + 1,
			})
		)
	end

	table.insert(
		children,
		Roact.createElement(CategoryCell, {
			text = data.textHeader,
			subtext = data.textDescription,
			icon = Assets.Images.TextChatIcon,
			layoutOrder = #children + 1,
			onActivated = function()
				self.props.selectReportCategory(Constants.Category.Text)
			end,
		})
	)

	table.insert(
		children,
		Roact.createElement(Divider, {
			LayoutOrder = #children + 1,
		})
	)

	if not self.props.playerFocusedFlow then
		table.insert(
			children,
			Roact.createElement(CategoryCell, {
				iconComponent = Roact.createElement(GameIcon, {
					gameId = game.GameId,
					iconSize = 33,
					cornerRadius = UDim.new(0, 8),
				}),
				text = data.experienceHeader,
				subtext = data.experienceDescription,
				layoutOrder = #children + 1,
				onActivated = function()
					self.props.selectReportCategory(Constants.Category.Experience)
				end,
			})
		)

		table.insert(
			children,
			Roact.createElement(Divider, {
				LayoutOrder = #children + 1,
			})
		)
	end

	table.insert(
		children,
		Roact.createElement(CategoryCell, {
			text = data.otherHeader,
			subtext = data.otherDescription,
			icon = Assets.Images.OtherIcon,
			layoutOrder = #children + 1,

			onActivated = function()
				self.props.selectReportCategory(Constants.Category.Other)
			end,
		})
	)

	table.insert(
		children,
		Roact.createElement(Divider, {
			LayoutOrder = #children + 1,
		})
	)

	return withStyle(function(p)
		local joined = Cryo.Dictionary.join(p.Theme, v)
		local joined2 = Cryo.Dictionary.join(p, { Theme = joined })
		return Roact.createElement(Provider, { style = joined2 }, {
			Roact.createElement(BarOnTopScrollingFrame, {
				Size = UDim2.fromScale(1, 1),
				CanvasSize = UDim2.new(1, 0, 0, 72),
				scrollingFrameRef = self.scrollingFrameRef,
			}, children),
		})
	end)
end

function ReportCategoryDialog:render()
	return withVoiceState(function(p)
		return withLocalization({
			titleText = "CoreScripts.InGameMenu.Report.MenuTitle",
			dismissText = "CoreScripts.InGameMenu.Report.Done",
			voiceHeader = "CoreScripts.InGameMenu.Report.Category.Header.Voice",
			voiceDescription = "CoreScripts.InGameMenu.Report.Category.Description.Voice",
			textHeader = "CoreScripts.InGameMenu.Report.Category.Header.Text",
			textDescription = "CoreScripts.InGameMenu.Report.Category.Description.Text",
			experienceHeader = "CoreScripts.InGameMenu.Report.Category.Header.Experience",
			experienceDescription = "CoreScripts.InGameMenu.Report.Category.Description.Experience",
			otherHeader = "CoreScripts.InGameMenu.Report.Category.Header.Other",
			otherDescription = "CoreScripts.InGameMenu.Report.Category.Description.Other",
		})(function(data)
			return Roact.createFragment({
				ModalDialog = Roact.createElement(ModalDialog, {
					visible = self.props.isReportCategoryMenuOpen,
					screenSize = if FFlagTopBarSignalizeScreenSize then self.state.screenSize else self.props.screenSize,
					titleText = data.titleText,
					contents = self:renderContents(p.voiceEnabled, data),
					showCloseButton = true,
					onDismiss = self.onCancel,
				}),
			})
		end)
	end)
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return {
		isReportCategoryMenuOpen = p.report.currentPage == Constants.Page.Category,
		reportType = p.report.reportType,
		targetPlayer = p.report.targetPlayer,
		screenSize = if FFlagTopBarSignalizeScreenSize then nil else p.displayOptions.screenSize,
		playerFocusedFlow = p.report.beginningReportType == Constants.ReportType.Player,
	}
end, function(callback)
	return {
		selectReportCategory = function(p)
			callback(SelectReportCategory(p))
		end,
		closeDialog = function()
			callback(EndReportFlow())
			SendAnalytics(Constants.Analytics.ReportType, Constants.Analytics.ReportFlowAbandoned, {
				source = Constants.Analytics.ReportType,
			})
			SessionUtility.endAbuseReportSession()
		end,
	}
end)(ReportCategoryDialog)