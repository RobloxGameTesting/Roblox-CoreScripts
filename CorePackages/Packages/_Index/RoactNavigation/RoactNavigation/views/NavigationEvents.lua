-- 5 of 5 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local Packages = root.Parent
local React = require(Packages.React)
local withNavigation = require(script.Parent.withNavigation)
local Events = require(root.Events)

local EventNameToPropName = {
	[Events.WillFocus] = "onWillFocus",
	[Events.DidFocus] = "onDidFocus",
	[Events.WillBlur] = "onWillBlur",
	[Events.DidBlur] = "onDidBlur",
}

local NavigationEvents = React.Component:extend("NavigationEvents")

function NavigationEvents:didMount()
	self:subscribeAll()
end

function NavigationEvents:didUpdate(prevProps)
	if self.props.navigation ~= prevProps.navigation then
		self:removeAll()
		self:subscribeAll()
	end
end

function NavigationEvents:willUnmount()
	self:removeAll()
end

function NavigationEvents:getPropListener(symbol)
	return self.props[EventNameToPropName[symbol]]
end

function NavigationEvents:subscribeAll()
	local navigation = self.props.navigation

	self.subscriptions = {}

	for symbol in EventNameToPropName do
		self.subscriptions[symbol] = navigation.addListener(symbol, function(...)
			local callback = self:getPropListener(symbol)
			if callback then
				callback(...)
			end
		end)
	end
end

function NavigationEvents:removeAll()
	for symbol in EventNameToPropName do
		local sub = self.subscriptions[symbol]
		if sub then
			sub.remove()
			self.subscriptions[symbol] = nil
		end
	end
end

function NavigationEvents:render()
	return nil
end

return withNavigation(NavigationEvents)