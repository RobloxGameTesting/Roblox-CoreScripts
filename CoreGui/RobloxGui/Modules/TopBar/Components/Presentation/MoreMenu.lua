local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local VRService = game:GetService("VRService")
local StarterGui = game:GetService("StarterGui")

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Signals2 = require(CorePackages.Packages.Signals)
local Display2 = require(CorePackages.Workspace.Packages.Display)

local ContextualMenu = UIBlox.App.Menu.ContextualMenu
local MenuDirection = UIBlox.App.Menu.MenuDirection
local Images = UIBlox.App.ImageSet.Images
local withStyle = UIBlox.Core.Style.withStyle

local parent = script.Parent.Parent
local parent2 = parent.Parent

local actions = parent2.Actions
local SetKeepOutArea = require(actions.SetKeepOutArea)
local RemoveKeepOutArea = require(actions.RemoveKeepOutArea)
local SetMoreMenuOpen = require(actions.SetMoreMenuOpen)

local Analytics = require(parent2.Analytics)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local fFlagEnableTopBarAnalytics = require(parent2.Flags.GetFFlagEnableTopBarAnalytics)()

local Constants = require(parent2.Constants)
local InputType = Constants.InputType

local IconButton = require(script.Parent.IconButton)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui.Modules
local TenFootInterface = require(Modules.TenFootInterface)
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub

local EmotesMenuMaster = require(Modules.EmotesMenu.EmotesMenuMaster)
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil
local BackpackScript = if not FFlagEnableNewBackpack then require(Modules.BackpackScript) else nil
local ChatSelector = require(Modules.ChatSelector)
local PlayerListManager = require(Modules.PlayerList.PlayerListManager)

local EmotesMenuConstants = require(Modules.EmotesMenu.Constants)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection

local FFlagMountCoreGuiBackpack = require(Modules.Flags.FFlagMountCoreGuiBackpack)

local iconscontrolsemoteOn = Images["icons/controls/emoteOn"]
local iconscontrolsemoteOff = Images["icons/controls/emoteOff"]

local MoreMenu = Roact.PureComponent:extend("MoreMenu")

MoreMenu.validateProps = t.strictInterface({
	layoutOrder = t.integer,

	moreMenuOpen = t.boolean,
	setMoreMenuOpen = t.callback,
	screenSize = if FFlagTopBarSignalizeScreenSize then nil else t.Vector2,
	isSmallTouchDevice = t.boolean,

	topBarEnabled = t.boolean,
	leaderboardEnabled = t.boolean,
	emotesEnabled = t.boolean,
	backpackEnabled = if FFlagMountCoreGuiBackpack then nil else t.boolean,

	leaderboardOpen = t.boolean,
	backpackOpen = t.boolean,
	emotesOpen = t.boolean,
	setKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
	removeKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
})

function MoreMenu:init()
	self.rootRef = Roact.createRef()
	if fFlagEnableTopBarAnalytics then
		self.analytics = Analytics.default
	end
	self.disposeUiScaleEffect = Signals2.createEffect(function(p)
		local displayStore = Display2.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)

	if FFlagMountCoreGuiBackpack then
		self:setState({
			mountBackpack = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack),
			vrShowMenuIcon = false,
		})

		StarterGui.CoreGuiChangedSignal:Connect(function(coreGuiType, mountBackpack: boolean)
			if coreGuiType == Enum.CoreGuiType.Backpack or coreGuiType == Enum.CoreGuiType.All then
				self:setState({ mountBackpack = mountBackpack })
			end
		end)
	else
		self:setState({ vrShowMenuIcon = false })
	end

	self.chatWasHidden = false

	self.boundAction = false

	function self.moreButtonActivated()
		self.props.setMoreMenuOpen(not self.props.moreMenuOpen)
		if self.analytics then
			self.analytics:onMoreMenuActivated()
		end
	end

	if FFlagTopBarSignalizeKeepOutAreas then
		self.keepOutAreasStore = CoreGuiCommon.Stores.GetKeepOutAreasStore(false)
	end

	if FFlagTopBarSignalizeScreenSize then
		local getViewportSize = Display2.GetDisplayStore(false).getViewportSize

		self.disposeScreenSize = Signals2.createEffect(function(p)
			self:setState({ screenSize = getViewportSize(p) })
		end)
	end
end

function MoreMenu:willUnmount()
	if FFlagTopBarSignalizeScreenSize then
		self.disposeScreenSize()
	end
	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end
end

function MoreMenu:renderWithStyle(p)
	local buttonProps = {}
	local flag = false
	local leaderboardEnabled = self.props.leaderboardEnabled

	if leaderboardEnabled then
		local icon = "rbxasset://textures/ui/TopBar/leaderboardOn.png"
		if not self.props.leaderboardOpen then
			icon = "rbxasset://textures/ui/TopBar/leaderboardOff.png"
		end
		table.insert(buttonProps, {
			icon = icon,
			text = RobloxTranslator:FormatByKey("CoreScripts.TopBar.Leaderboard"),
			onActivated = function()
				local leaderboardOpen = self.props.leaderboardOpen
				if VRService.VREnabled then
					local InGameMenu = require(RobloxGui.Modules.InGameMenu)
					InGameMenu.openPlayersPage()
				else
					PlayerListManager:SetVisibility(not PlayerListManager:GetSetVisible())
					self.props.setMoreMenuOpen(false)
				end
				if self.analytics then
					self.analytics:onLeaderboardActivated(not leaderboardOpen)
				end
			end,
		})
		flag = true
	end

	if self.props.emotesEnabled then
		local icon = iconscontrolsemoteOn
		if not self.props.emotesOpen then
			icon = iconscontrolsemoteOff
		end

		local _emoteMenuOpenKey = EmotesMenuConstants.EmoteMenuOpenKey

		table.insert(buttonProps, {
			icon = icon,
			text = RobloxTranslator:FormatByKey("CoreScripts.TopBar.Emotes"),
			onActivated = function()
				if EmotesMenuMaster:isOpen() then
					EmotesMenuMaster:close()
				else
					if self.chatWasHidden then
						ChatSelector:SetVisible(true)
						self.chatWasHidden = false
					end
					EmotesMenuMaster:open()
				end
				self.props.setMoreMenuOpen(false)
				if self.analytics then
					self.analytics:onEmotesActivated(EmotesMenuMaster:isOpen())
				end
			end,
		})
		flag = true
	end

	local v
	if FFlagMountCoreGuiBackpack then
		v = self.state.mountBackpack
	else
		v = self.props.backpackEnabled
	end

	if v then
		local icon = "rbxasset://textures/ui/TopBar/inventoryOn.png"
		if not self.props.backpackOpen then
			icon = "rbxasset://textures/ui/TopBar/inventoryOff.png"
		end

		table.insert(buttonProps, {
			icon = icon,
			text = RobloxTranslator:FormatByKey("CoreScripts.TopBar.Inventory"),
			onActivated = function()
				if FFlagEnableNewBackpack then
					features.toggleVisibility(features.FeatureName.Backpack)
					self.props.setMoreMenuOpen(false)
					if self.analytics then
						self.analytics:onInventoryActivated(features.getVisibility(features.FeatureName.Backpack))
					end
				else
					BackpackScript:OpenClose()
					self.props.setMoreMenuOpen(false)
					if self.analytics then
						self.analytics:onInventoryActivated(BackpackScript.IsOpen)
					end
				end
			end,
		})
		flag = true
	end

	local screenSize = if FFlagTopBarSignalizeScreenSize then self.state.screenSize else self.props.screenSize

	local udim = UDim2.new(0, 324, 0, screenSize.Y)
	if screenSize.X < 450 then
		udim = UDim2.new(0, screenSize.X - 24, 0, screenSize.Y)
	end

	local icon = "rbxasset://textures/ui/TopBar/moreOn.png"
	if not self.props.moreMenuOpen then
		icon = "rbxasset://textures/ui/TopBar/moreOff.png"
	end

	local visible = not TenFootInterface:IsEnabled() and self.props.topBarEnabled and flag and not VRService.VREnabled

	local function fn(current)
		if visible and current then
			if FFlagTopBarSignalizeKeepOutAreas then
				self.keepOutAreasStore.setKeepOutArea(
					Constants.MoreMenuKeepOutAreaId,
					current.AbsolutePosition,
					current.AbsoluteSize
				)
			else
				self.props.setKeepOutArea(
					Constants.MoreMenuKeepOutAreaId,
					current.AbsolutePosition,
					current.AbsoluteSize
				)
			end
		elseif FFlagTopBarSignalizeKeepOutAreas then
			self.keepOutAreasStore.removeKeepOutArea(Constants.MoreMenuKeepOutAreaId)
		else
			self.props.removeKeepOutArea(Constants.MoreMenuKeepOutAreaId)
		end
	end
	if self.rootRef.current then
		fn(self.rootRef.current)
	end

	return Roact.createElement("Frame", {
		Visible = visible,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 32, 1, 0),
		LayoutOrder = self.props.layoutOrder,
		[Roact.Change.AbsoluteSize] = fn,
		[Roact.Change.AbsolutePosition] = fn,
		[Roact.Ref] = self.rootRef,
	}, {
		OpenButton = Roact.createElement(IconButton, {
			icon = icon,
			iconSize = 24,

			onActivated = self.moreButtonActivated,
		}),

		MoreMenuContainer = Roact.createElement("Frame", {
			ZIndex = 3,
			BackgroundTransparency = 1,

			Position = UDim2.new(1, 12, 0, 0),
			Size = udim,
			AnchorPoint = Vector2.new(1, 0),
		}, {
			ContextualMenu = Roact.createElement(ContextualMenu, {
				buttonProps = buttonProps,
				open = self.props.moreMenuOpen,
				menuDirection = MenuDirection.Down,
				openPositionY = UDim.new(0, Constants.TopBarHeight * self.state.UiScale + 12),

				background = p.Theme.BackgroundUIContrast,
				closeBackgroundVisible = false,
				screenSize = screenSize,
				onDismiss = function()
					self.props.setMoreMenuOpen(false)
					PlayerListManager:SetMinimized(false)
				end,
			}),
		}),
		ShowTopBarListener = Roact.createElement(ExternalEventConnection, {
			event = VRHub.ShowTopBarChanged.Event,
			callback = function()
				self:setState({
					vrShowMenuIcon = VRService.VREnabled and VRHub.ShowTopBar and flag,
				})
			end,
		}),
	})
end

function MoreMenu:render()
	return withStyle(function(p)
		return self:renderWithStyle(p)
	end)
end

function MoreMenu:updateActionBound()
	if self.props.moreMenuOpen then
		ContextActionService:BindCoreAction(
			"CloseMoreMenuAction",
			function(_, userInputState, _)
				if userInputState == Enum.UserInputState.Begin then
					self.props.setMoreMenuOpen(false)
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end,
			false,
			Enum.KeyCode.Escape
		)

		self.boundAction = true
	elseif self.boundAction then
		ContextActionService:UnbindCoreAction("CloseMoreMenuAction")

		self.boundAction = false
	end
end

function MoreMenu:didUpdate(p, _)
	if self.props.moreMenuOpen ~= p.moreMenuOpen then
		PlayerListManager:SetMinimized(self.props.moreMenuOpen)

		self:updateActionBound()

		local screenSize = if FFlagTopBarSignalizeScreenSize then self.state.screenSize else self.props.screenSize

		if screenSize.X < 600 then
			if self.props.moreMenuOpen and ChatSelector:GetVisibility() then
				self.chatWasHidden = true
				ChatSelector:SetVisible(false)
			elseif not self.props.moreMenuOpen and self.chatWasHidden then
				ChatSelector:SetVisible(true)
				self.chatWasHidden = false
			end
		end
	end
end

local function mapStateToProps(data)
	return {
		screenSize = if FFlagTopBarSignalizeScreenSize then nil else data.displayOptions.screenSize,
		moreMenuOpen = data.moreMenu.open,

		isSmallTouchDevice = data.displayOptions.isSmallTouchDevice,
		topBarEnabled = data.displayOptions.topbarEnabled,

		leaderboardEnabled = data.coreGuiEnabled[Enum.CoreGuiType.PlayerList],
		emotesEnabled = data.moreMenu.emotesEnabled and data.coreGuiEnabled[Enum.CoreGuiType.EmotesMenu],
		backpackEnabled = if FFlagMountCoreGuiBackpack then nil else data.coreGuiEnabled[Enum.CoreGuiType.Backpack],

		leaderboardOpen = data.moreMenu.leaderboardOpen,
		backpackOpen = data.moreMenu.backpackOpen,
		emotesOpen = data.moreMenu.emotesOpen,
	}
end

local function mapDispatchToProps(callback)
	return {
		setMoreMenuOpen = function(moreMenuOpen)
			return callback(SetMoreMenuOpen(moreMenuOpen))
		end,
		setKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas
			then nil
			else function(p, p2, p3)
				return callback(SetKeepOutArea(p, p2, p3))
			end,
		removeKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas
			then nil
			else function(p)
				return callback(RemoveKeepOutArea(p))
			end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(MoreMenu)