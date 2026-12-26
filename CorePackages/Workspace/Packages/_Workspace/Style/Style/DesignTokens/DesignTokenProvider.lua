local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent
local ArgCheck = require(parent.ArgCheck)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local useUiModeInfo = RobloxAppHooks.useUiModeInfo
local UIBlox = require(parent.UIBlox)
local Context = UIBlox.Style.Context
local DesignTokenContext = require(script.Parent.DesignTokenContext)

local function DesignTokenProvider(props)
	local context = React.useContext(Context)
	local uiModeInfo = useUiModeInfo()
	local propsUiModeInfo = props.uiModeInfo or uiModeInfo

	local tokenMappers = props.tokenMappers
	local keys = Cryo.Dictionary.keys(tokenMappers)
	local tokens = context.style.Tokens

	ArgCheck.assert(tokens, "Design Tokens not found, ensure AppStyleProvider has been configured correctly.")

	if not tokens.LuaApps then
		tokens = Cryo.Dictionary.join(tokens, { LuaApps = {} })
	end

	tokens = Cryo.List.foldLeft(keys, function(p, key)
		local clone = table.clone(p.LuaApps)
		local tokenMapper = tokenMappers[key]
		clone[key] = tokenMapper(propsUiModeInfo, tokens)

		return Cryo.Dictionary.join(p, { LuaApps = clone })
	end, tokens)

	return React.createElement(DesignTokenContext.Provider, { value = tokens }, props.children)
end

return DesignTokenProvider