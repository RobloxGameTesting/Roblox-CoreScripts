local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local t = require(CorePackages.Packages.t)

local Package = script.Parent.Parent
local Dependencies = require(Package.Dependencies)
local BarOnTopScrollingFrame = require(Dependencies.BarOnTopScrollingFrame)
local Divider = require(Dependencies.Divider)
local PlayerCell = require(Dependencies.PlayerCell)
local PlayerSearchPredicate = require(Dependencies.PlayerSearchPredicate)
local SearchBar = require(Dependencies.SearchBar)
local ThemedTextLabel = require(Dependencies.ThemedTextLabel)
local withLocalization = require(Dependencies.withLocalization)

local NavigateBack = require(Package.Actions.NavigateBack)
local EndReportFlow = require(Package.Actions.EndReportFlow)
local SelectReportListing = require(Package.Actions.SelectReportListing)
local Assets = require(Package.Resources.Assets)
local Constants = require(Package.Resources.Constants)
local ModalDialog = require(Package.Components.ModalDialog)
local GameCell = require(Package.Components.GameCell)
local SendAnalytics = require(Package.Utility.SendAnalytics)
local SessionUtility = require(Package.Utility.SessionUtility)

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local VoiceIndicatorFunc = require(RobloxGui.Modules.VoiceChat.Components.VoiceIndicatorFunc)
local VoiceStateContext = require(RobloxGui.Modules.VoiceChat.VoiceStateContext)
local VoiceChatConstants = require(RobloxGui.Modules.VoiceChat.Constants)
local React = require(CorePackages.Packages.React)

local Colors = UIBlox.App.Style.Colors

local HeaderBar = UIBlox.App.Bar.HeaderBar
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Provider = UIBlox.Core.Style.Provider
local Images = UIBlox.App.ImageSet.Images
local withStyle = UIBlox.Core.Style.withStyle

local UserLib = require(CorePackages.Workspace.Packages.UserLib)
local isPlayerVerified = UserLib.Utils.isPlayerVerified
local makeBackButton = require(CorePackages.Workspace.Packages.AppHeaderBar).makeBackButton

local v = {
	BackgroundDefault = {
		Color = Colors.Flint,
		Transparency = 1,
	},
}

local ReportMenu = Roact.PureComponent:extend("ReportMenu")

local function fn(p)
	local context = React.useContext(VoiceStateContext.Context)
	if not context.voiceEnabled then
		return nil
	end
	return React.createElement(VoiceIndicatorFunc, Cryo.Dictionary.join(p, {}))
end

ReportMenu.validateProps = t.strictInterface({
	isReportMenuOpen = t.boolean,
	screenSize = t.Vector2,
	closeDialog = t.callback,
	openReportDialog = t.callback,
	canNavigateBack = t.boolean,
	reportCategory = t.optional(t.string),
	navigateBack = t.optional(t.callback),
})

function ReportMenu:init()
	self.scrollingFrameRef = Roact.createRef()

	self.state = {
		isFilterMode = false,
		filterText = nil,
	}

	function self.onSearch()
		self:setState({ isFilterMode = true, filterText = "" })
	end

	function self.onTextChanged(filterText)
		self:setState({ filterText = filterText })
	end

	function self.onCancel()
		self:setState({
			isFilterMode = false,
			filterText = Roact.None,
		})
	end

	function self.scrollToTop()
		local value = self.scrollingFrameRef:getValue()
		if value then
			value:scrollToTop()
		end
	end

	function self.navigateBack()
		self.props.navigateBack(self.state.filterText ~= nil)
	end

	function self.closeDialog()
		self.props.closeDialog(self.state.filterText ~= nil)
	end

	self.layoutBindings = {}
	function self.getLayoutBinding(key, value)
		local layoutBinding = self.layoutBindings[key]
		if not layoutBinding then
			local binding, setValue = Roact.createBinding(value)
			layoutBinding = {
				valueBinding = binding,
				setValue = setValue,
				value = value,
			}
			self.layoutBindings[key] = layoutBinding
		end

		if layoutBinding.value ~= value then
			layoutBinding.value = value
			layoutBinding.setValue(value)
		end

		return layoutBinding.valueBinding
	end

	function self.playerIsVoiceActive(p: number): boolean
		return default.participants[tostring(p)] ~= nil
	end

	self.sortedUserIds = {}
end

local function sortPlayers(a, b): boolean
	return a.DisplayName:lower() < b.DisplayName:lower()
end

function ReportMenu:getPlayerList()
	local players = {}
	local sorted = Cryo.List.sort(Players:GetPlayers(), sortPlayers)

	for _, player in ipairs(sorted) do
		if player ~= Players.LocalPlayer then
			if
				not self.state.isFilterMode
				or PlayerSearchPredicate(self.state.filterText, player.Name, player.DisplayName)
			then
				table.insert(players, player)
			end
		end
	end

	local sorted2 = Cryo.List.sort(players, function(a, b)
		return a.DisplayName:lower() < b.DisplayName:lower()
	end)
	return sorted2
end

local dict = {
	[Constants.Category.Voice] = "CoreScripts.InGameMenu.Report.Title.VoiceChat",
	[Constants.Category.Text] = "CoreScripts.InGameMenu.Report.Title.TextChat",
	[Constants.Category.Other] = "CoreScripts.InGameMenu.Report.Title.Other",
}

function ReportMenu:categoryTitle()
	return dict[self.props.reportCategory] or "CoreScripts.InGameMenu.Report.MenuTitle"
end

function ReportMenu:renderHeaderBar()
	local renderLeft = if self.props.canNavigateBack
		then makeBackButton(self.navigateBack)
		else function()
			return Roact.createElement(IconButton, {
				iconSize = IconSize.Medium,
				icon = Images["icons/navigation/close"],
				onActivated = self.closeDialog,
			})
		end

	if not self.state.isFilterMode then
		return withLocalization({ titleText = self:categoryTitle() })(function(p)
			return Roact.createElement(HeaderBar, {
				backgroundTransparency = 1,
				barHeight = 48,
				renderLeft = renderLeft,
				renderRight = function()
					return Roact.createElement(IconButton, {
						iconSize = IconSize.Medium,
						icon = Images["icons/common/search"],
						onActivated = self.onSearch,
					})
				end,
				onHeaderActivated = self.scrollToTop,
				title = p.titleText,
			})
		end)
	end
	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 6),
		Size = UDim2.new(1, -48, 1, -12),
	}, {
		Roact.createElement(SearchBar, {
			size = UDim2.fromScale(1, 1),
			text = self.state.filterText,
			autoCaptureFocus = true,
			onTextChanged = self.onTextChanged,
			onCancelled = self.onCancel,
		}),
	})
end

function ReportMenu:renderContents()
	local props = self.props
	local isVoice = self.props.reportCategory == Constants.Category.Voice

	local count = 0
	local children = {
		ListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	if not self.state.isFilterMode and self.props.reportCategory == Constants.Category.None then
		children.GameCell = Roact.createElement(GameCell, {
			gameId = game.GameId,
			layoutOrder = self.getLayoutBinding("GameCell", count),
			onActivated = function()
				props.openReportDialog(Constants.ReportType.Place, nil)
			end,
		})
	end
	count += 1
	local yOffset = 72

	local playerList = self:getPlayerList()
	local recentUsersInteractionData = {}
	if isVoice then
		recentUsersInteractionData = default:getRecentUsersInteractionData()
	end

	self.sortedUserIds = {}

	for _, player in pairs(playerList) do
		local userId = tostring(player.UserId)

		if isVoice and not recentUsersInteractionData[tostring(player.UserId)] then
			continue
		end
		table.insert(self.sortedUserIds, player.UserId)

		local memoKey = 0
		if isVoice then
			memoKey += 1
		end
		if self.props.isReportMenuOpen then
			memoKey += 2
		end
		children["Divider" .. userId] = Roact.createElement(Divider, {
			LayoutOrder = self.getLayoutBinding("Divider" .. userId, count),
			Size = UDim2.new(1, 0, 0, 1),
		})
		count += 1

		children["PlayerCell" .. userId] = Roact.createElement(PlayerCell, {
			userId = player.UserId,
			username = player.Name,
			displayName = player.DisplayName,
			hasVerifiedBadge = isPlayerVerified(player),
			isOnline = true,
			isSelected = false,
			LayoutOrder = self.getLayoutBinding("PlayerCell" .. userId, count),
			onActivated = function()
				props.openReportDialog(Constants.ReportType.Player, player)
			end,
			memoKey = memoKey,
		}, {
			VoiceIndicator = isVoice and self.props.isReportMenuOpen and Roact.createElement(fn, {
				userId = tostring(player.UserId),
				hideOnError = true,
				iconStyle = "SpeakerLight",
				size = UDim2.fromOffset(36, 36),
				onClicked = function()
					default:ToggleMutePlayer(
						player.UserId,
						VoiceChatConstants.VOICE_CONTEXT_TYPE.REPORT_MENU
					)
				end,
			}) or nil,
		})
		count += 1

		yOffset += 73
	end
	children.DividerEnd = Roact.createElement(Divider, {
		LayoutOrder = self.getLayoutBinding("DividerEnd", count),
		Size = UDim2.new(1, 0, 0, 1),
	})

	return withStyle(function(p)
		local joined = Cryo.Dictionary.join(p.Theme, v)
		local joined2 = Cryo.Dictionary.join(p, { Theme = joined })
		return Roact.createElement(Provider, { style = joined2 }, {
			Roact.createElement(BarOnTopScrollingFrame, {
				Size = UDim2.fromScale(1, 1),
				CanvasSize = UDim2.new(1, 0, 0, yOffset),
				scrollingFrameRef = self.scrollingFrameRef,
			}, children),
		})
	end)
end

function ReportMenu:render()
	local hasReportCategory = self.props.reportCategory ~= nil

	return Roact.createFragment({
		ModalDialog = Roact.createElement(ModalDialog, {
			visible = self.props.isReportMenuOpen,
			screenSize = self.props.screenSize,
			headerBar = self:renderHeaderBar(),
			showCloseButton = not hasReportCategory,
			contents = self:renderContents(),
			onDismiss = self.closeDialog,
		}),
	})
end

function ReportMenu:didUpdate(p)
	if p.isReportMenuOpen and not self.props.isReportMenuOpen then
		self:setState({
			isFilterMode = false,
			filterText = Roact.None,
		})
		local value = self.scrollingFrameRef:getValue()
		if value and value.CanvasPosition.Y > 0 then
			value.CanvasPosition = Vector2.new(0, 0)
		end
	end
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return {
		isReportMenuOpen = p.report.currentPage == Constants.Page.Listing,
		screenSize = p.displayOptions.screenSize,
		reportCategory = p.report.reportCategory,
		canNavigateBack = #p.report.history > 1,
	}
end, function(callback)
	return {
		navigateBack = function(filterTextChanged)
			callback(NavigateBack())
			SendAnalytics(Constants.Page.Listing, Constants.Analytics.ReportFlowBack, {
				source = Constants.Page.Listing,
				filterTextChanged = filterTextChanged,
			})
		end,
		closeDialog = function(filterTextChanged)
			callback(EndReportFlow())
			SendAnalytics(Constants.Page.Listing, Constants.Analytics.ReportFlowAbandoned, {
				source = Constants.Page.Listing,
				filterTextChanged = filterTextChanged,
			})
			SessionUtility.endAbuseReportSession()
		end,
		openReportDialog = function(reportType, p, p2)
			callback(SelectReportListing(reportType, p, p2))
			SendAnalytics(Constants.Page.Listing, Constants.Analytics.ReportFlowAdvance, {
				source = Constants.Page.Listing,
				reportType = reportType,
			})
		end,
	}
end)(ReportMenu)