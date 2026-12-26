local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")
local parent = PlayerContextualMenu.Parent
local React = require(parent.React)

local HttpRequestContext = require(script.Parent.HttpRequest.HttpRequestContext)
local DefaultHttpRequestInstance = require(script.Parent.HttpRequest.DefaultHttpRequestInstance)

local PlayerContextualMenuContainer = require(PlayerContextualMenu.Components.PlayerContextualMenuContainer)

local function PlayerContextualMenuEntrypoint(props)
	return React.createElement(HttpRequestContext.Provider, {
		value = props.httpRequest or DefaultHttpRequestInstance,
	}, {
		app = React.createElement(PlayerContextualMenuContainer, props),
	})
end

return PlayerContextualMenuEntrypoint