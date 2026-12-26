local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local InExperienceTransferFlow = require(CurrencyTransfers.Flows.InExperienceTransferFlow)
local InExperienceTransferUpsellApp = require(CurrencyTransfers.Components.InExperienceTransferUpsellApp)
local useInExperienceTransferListenerEffect = require(CurrencyTransfers.Hooks.useInExperienceTransferListenerEffect)

local function InExperienceTransferApp()
	local initiateResponse, setInitiateResponse = React.useState(nil)

	local callback = React.useCallback(function(p)
		setInitiateResponse(function(p2)
			if p2 ~= nil then
				return p2
			end
			return p
		end)
	end, {})

	local onClose = React.useCallback(function()
		setInitiateResponse(nil)
	end, {})

	useInExperienceTransferListenerEffect(callback)

	local inExperienceTransferFlow = React.useMemo(function()
		if initiateResponse == nil then
			return nil
		end
		return InExperienceTransferFlow({
			initiateResponse = initiateResponse,
			onClose = onClose,
		})
	end, { initiateResponse, onClose })

	local upsellApp
	if SharedFlags.GetEngineFeatureEnablePromptRobuxTransferDedicatedUpsellEvent() then
		upsellApp = React.createElement(InExperienceTransferUpsellApp)
	end

	local flowScreen
	if inExperienceTransferFlow then
		flowScreen = React.createElement("ScreenGui", {
			ScreenInsets = Enum.ScreenInsets.None,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 8,
		}, { InExperienceTransferFlow = inExperienceTransferFlow })
	end

	if not flowScreen and not upsellApp then
		return nil
	end

	if not upsellApp then
		return flowScreen
	end

	return React.createElement(React.Fragment, nil, {
		FlowScreen = flowScreen,
		UpsellApp = upsellApp,
	})
end

return InExperienceTransferApp