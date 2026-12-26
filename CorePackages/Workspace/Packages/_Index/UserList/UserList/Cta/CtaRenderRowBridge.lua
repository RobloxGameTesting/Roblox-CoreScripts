local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Types = require(UserList.Common.Types)

local useCtaRenderRow = require(UserList.Hooks.useCtaRenderRow)

local function CtaRenderRowBridge(data)
	local ctaRenderRow = useCtaRenderRow(data.ctaConfig, data.renderRow)
	return data.render(ctaRenderRow)
end

return CtaRenderRowBridge