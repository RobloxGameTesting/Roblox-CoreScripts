local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local ProfileCtaService = require(parent.ProfileCtaService)
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)

local CtaRow = require(UserList.Cta.CtaRow)
local SurfaceJoinCtaRow = require(UserList.Cta.SurfaceJoinCtaRow)
local useCtaActionHandlers = require(script.Parent.useCtaActionHandlers)
local Constants = require(UserList.Common.Constants)
local FFlagUserListCanonicalCtaAnalytics = require(UserList.Flags.FFlagUserListCanonicalCtaAnalytics)
local FFlagUserListDefaultCtaWidths = require(parent.SharedFlags).FFlagUserListDefaultCtaWidths
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions

local ProfileCTAService = ProfileCtaService.ProfileCTAService

local v = {}

local function useCtaRenderRow(p, renderRow)
	React.useEffect(function()
		local result = ProfileCTAService.connectRealTimeUpdates()
		return function()
			result.Disconnect()
		end
	end, {})

	local actionHandlers = useCtaActionHandlers(p)

	local ctaConfig = React.useMemo(function()
		if FFlagUserListDefaultCtaWidths and p and (p.primaryCtaMinWidth == nil or p.primaryCtaMaxWidth == nil) then
			local clone = table.clone(p)
			clone.primaryCtaMinWidth = p.primaryCtaMinWidth or Constants.DEFAULT_PRIMARY_CTA_MIN_WIDTH
			clone.primaryCtaMaxWidth = p.primaryCtaMaxWidth or Constants.DEFAULT_PRIMARY_CTA_MAX_WIDTH
			return clone
		end
		return p
	end, { p })

	return React.useMemo(function()
		local ctaRow =
			if FFlagUserListSurfaceExtensions and ctaConfig and ctaConfig.join then SurfaceJoinCtaRow else CtaRow

		return function(createRow, entity, p: number)
			if entity.type ~= Enums.EntityType.User then
				if renderRow then
					return renderRow(createRow, entity, p)
				end
				return createRow(v)
			end
			return React.createElement(ctaRow, {
				createRow = createRow,
				entity = entity,
				actionHandlers = actionHandlers,
				ctaConfig = ctaConfig,
				index = if FFlagUserListCanonicalCtaAnalytics then p elseif renderRow then p else nil,
				renderRow = renderRow,
			})
		end
	end, { actionHandlers, ctaConfig, renderRow })
end

return useCtaRenderRow