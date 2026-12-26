local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local GuiService = game:GetService("GuiService")
local AppStorageService = game:GetService("AppStorageService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox
local Promise = InGameMenuDependencies.Promise
local fullscreenTitleBar = UIBlox.App.Bar.FullscreenTitleBar

local Package = script.Parent.Parent
local InGameMenuPolicy = require(Package.InGameMenuPolicy)

local OpenEducationalPopup = require(Package.Thunks.OpenEducationalPopup)
local StartLeavingGame = require(Package.Actions.StartLeavingGame)

local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)
local UserLocalStore = require(Package.Utility.UserLocalStore)

local GetFIntFullscreenTitleBarTriggerDelayMillis = require(Package.Flags.GetFIntFullscreenTitleBarTriggerDelayMillis)

local GetFFlagFullscreenTitleBarInjectGameServices = require(Package.Flags.GetFFlagFullscreenTitleBarInjectGameServices)
local GetFFlagFixFullscreenTitleBarPromiseCancel = require(Package.Flags.GetFFlagFixFullscreenTitleBarPromiseCancel)

local FullscreenTitleBar = Roact.PureComponent:extend("FullscreenTitleBar")

FullscreenTitleBar.validateProps = t.strictInterface({
	titleText = t.optional(t.string),
	displayOrder = t.integer,
	isMenuOpen = t.boolean,
	isEducationalPopupEnabled = t.boolean,
	maxDisplayCount = t.integer,
	openEducationalPopup = t.callback,
	startLeavingGame = t.callback,
	userGameSettings = t.optional(t.union(t.Instance, t.table)),
	guiService = t.optional(t.union(t.Instance, t.table)),
	appStorageService = t.optional(t.union(t.Instance, t.table)),
})

FullscreenTitleBar.defaultProps = {
	titleText = "Roblox",
	userGameSettings = UserGameSettings,
	guiService = GuiService,
	appStorageService = AppStorageService,
}

function FullscreenTitleBar:init()
	self.userGameSettings = GetFFlagFullscreenTitleBarInjectGameServices() and self.props.userGameSettings
		or UserGameSettings

	self.guiService = GetFFlagFullscreenTitleBarInjectGameServices() and self.props.guiService or GuiService
	self.appStorageService = GetFFlagFullscreenTitleBarInjectGameServices() and self.props.appStorageService
		or AppStorageService

	self:setState({
		isTriggered = false,
		fullscreenEnabled = self.userGameSettings:InFullScreen(),
	})

	function self.onFullscreenChanged(fullscreenEnabled)
		self:setState({
			fullscreenEnabled = fullscreenEnabled,
			isTriggered = false,
		})
	end

	function self.triggerTitleBar()
		local v = GetFIntFullscreenTitleBarTriggerDelayMillis() / 1000
		if v > 0 then
			self.triggerTitleBarPromise = Promise.delay(v):andThenCall(function()
				self.triggerTitleBarPromise = nil
				if not self.state.isTriggered then
					self:setState({ isTriggered = true })
				end
			end)
		elseif not self.state.isTriggered then
			self:setState({ isTriggered = true })
		end
	end

	function self.cancelTriggerTitleBar()
		if self.triggerTitleBarPromise then
			self.triggerTitleBarPromise:cancel()
			self.triggerTitleBarPromise = nil
		end
	end

	function self.hideTitleBar()
		if self.state.isTriggered then
			self:setState({ isTriggered = false })
		end
	end

	function self.exitFullscreen()
		self.hideTitleBar()
		self.guiService:ToggleFullscreen()
	end

	function self.closeRoblox()
		self.hideTitleBar()

		if self.props.isEducationalPopupEnabled then
			local userLocalStore = UserLocalStore.new()
			self.props.openEducationalPopup(self.guiService, userLocalStore, self.props.maxDisplayCount)
		else
			self.props.startLeavingGame()
		end
	end

	function self.onDisappear()
		if self.hideTitleBarPromise then
			if GetFFlagFixFullscreenTitleBarPromiseCancel() then
				self.hideTitleBarPromise:cancel()
			else
				self.hideTitleBarPromise.cancel()
			end
			self.hideTitleBarPromise = nil
		end

		self.hideTitleBarPromise = Promise.delay(0.5):andThenCall(function()
			self.hideTitleBarPromise = nil
			self.hideTitleBar()
		end)
	end

	function self.mouseReenter()
		if self.state.isTriggered and self.hideTitleBarPromise then
			self.hideTitleBarPromise:cancel()
			self.hideTitleBarPromise = nil
		end
	end
end

function FullscreenTitleBar:render()
	return Roact.createFragment({
		FullscreenChangedEvent = Roact.createElement(ExternalEventConnection, {
			event = self.userGameSettings.FullscreenChanged,
			callback = self.onFullscreenChanged,
		}),
		FullscreenTitleBar = Roact.createElement(Roact.Portal, { target = CoreGui }, {
			InGameFullscreenTitleBarScreen = Roact.createElement("ScreenGui", {
				Enabled = self.state.fullscreenEnabled,
				IgnoreGuiInset = true,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				DisplayOrder = self.props.displayOrder,
			}, {
				TriggerArea = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 1),
					[Roact.Event.MouseEnter] = self.triggerTitleBar,
					[Roact.Event.MouseLeave] = self.cancelTriggerTitleBar,
				}),
				Bar = Roact.createElement(fullscreenTitleBar, {
					title = self.props.titleText,
					isTriggered = self.state.isTriggered,
					onDisappear = self.onDisappear,
					onHover = self.mouseReenter,
					exitFullscreen = self.exitFullscreen,
					closeRoblox = self.closeRoblox,
				}),
			}),
		}),
	})
end

function FullscreenTitleBar:didUpdate(p)
	if not p.isMenuOpen and self.props.isMenuOpen then
		self.hideTitleBar()
	end
end

function FullscreenTitleBar:willUnmount()
	if self.hideTitleBarPromise then
		self.hideTitleBarPromise:cancel()
	end

	if self.triggerTitleBarPromise then
		self.triggerTitleBarPromise:cancel()
	end
end

FullscreenTitleBar = InGameMenuPolicy.connect(function(p, _)
	return {
		isEducationalPopupEnabled = p.enableEducationalPopup(),
		maxDisplayCount = p.educationalPopupMaxDisplayCount(),
	}
end)(FullscreenTitleBar)

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return { isMenuOpen = p.isMenuOpen }
end, function(callback)
	return {
		openEducationalPopup = function(guiService, userLocalStore, maxDisplayCount)
			return callback(OpenEducationalPopup(guiService, userLocalStore, maxDisplayCount))
		end,
		startLeavingGame = function()
			callback(StartLeavingGame())
		end,
	}
end)(FullscreenTitleBar)