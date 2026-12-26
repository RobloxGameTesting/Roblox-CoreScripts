local UserList = script:FindFirstAncestor("UserList")
local Types = require(UserList.Common.Types)
local ClientCtaRegistry = require(script.Parent.ClientCtaRegistry)

local function mapClientActionsToRowCta(byHandlerKey, p: string, flag: boolean, data, p2: number?)
	local clientActions = if data then data.clientActions else nil
	if not clientActions or flag then
		return nil
	end

	for _, clientAction in clientActions do
		local clientCta = ClientCtaRegistry[clientAction]
		local fn = if clientCta and clientCta.handlerKey then byHandlerKey[clientCta.handlerKey] else nil
		if clientCta and fn then
			return {
				primaryCta = {
					type = clientCta.buttonType,
					onActivated = function()
						fn(p, p2)
					end,
					variant = clientCta.variant,
					minWidth = if data then data.primaryCtaMinWidth else nil,
					maxWidth = if data then data.primaryCtaMaxWidth else nil,
				},
				secondaryCta = nil,
			}
		end
	end

	return nil
end

return mapClientActionsToRowCta