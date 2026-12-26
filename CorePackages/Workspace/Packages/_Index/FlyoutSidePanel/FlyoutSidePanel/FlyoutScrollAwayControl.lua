local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local Signals = require(parent.Signals)
local VisibilityControl = require(parent.AppNavBar).VisibilityControl
local getDrawerVisibleStore = require(parent.Drawer).Stores.GetDrawerVisibleStore

local class = {
	scrollAwayEnabled = false,
	flyoutVisible = false,
	contextualMenuVisible = false,
	flyoutVisibleStore = nil,
	disposeFlyoutVisibleEffect = nil,
}

class.__index = class

local instance

function class.getInstance()
	if not instance then
		instance = {}
		setmetatable(instance, class)
		instance:initialize()
	end
	return instance
end

function class:initialize()
	self.flyoutVisibleStore = getDrawerVisibleStore(false)
	self.disposeFlyoutVisibleEffect = Signals.createEffect(function(p)
		local drawerVisible = self.flyoutVisibleStore.getDrawerVisible(p)
		self.flyoutVisible = drawerVisible
		self:updateScrollAwayState()
	end)
end

function class:updateScrollAwayState()
	local enabled = self.scrollAwayEnabled and not self.flyoutVisible and not self.contextualMenuVisible
	VisibilityControl.setEnabled(enabled)
end

function class:setScrollAwayEnabled(scrollAwayEnabled: boolean)
	self.scrollAwayEnabled = scrollAwayEnabled
	self:updateScrollAwayState()
end

function class:setContextualMenuVisible(contextualMenuVisible: boolean)
	self.contextualMenuVisible = contextualMenuVisible
	self:updateScrollAwayState()
end

local FlyoutScrollAwayControl = {}

function FlyoutScrollAwayControl.setScrollAwayEnabled(scrollAwayEnabled: boolean)
	return class.getInstance():setScrollAwayEnabled(scrollAwayEnabled)
end
function FlyoutScrollAwayControl.setContextualMenuVisible(contextualMenuVisible: boolean)
	return class.getInstance():setContextualMenuVisible(contextualMenuVisible)
end

return FlyoutScrollAwayControl