local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Types = require(AmpV2Wizard.Types)
local FFlagAmpV2WizardSharedLauncher = require(AmpV2Wizard.FFlagAmpV2WizardSharedLauncher)

local FlowApiProvider = if not FFlagAmpV2WizardSharedLauncher then require(AmpV2Wizard.FlowApiProvider) else nil

local ComponentRegistry = if not FFlagAmpV2WizardSharedLauncher then require(AmpV2Wizard.ComponentRegistry) else nil

local buildEntrypointRequest =
	if not FFlagAmpV2WizardSharedLauncher then require(AmpV2Wizard.buildEntrypointRequest) else nil

local useAmpUpsellLauncher = require(AmpV2Wizard.useAmpUpsellLauncher)
if not FFlagAmpV2WizardSharedLauncher then
	require(AmpV2Wizard.useWizardWalker)
end

local function fragmentHasEntry(entry): boolean -- 1 equivalent call inferred from this helper
	return entry.entry ~= nil and entry.entry ~= ""
end

local function useAmpUpsell(data)
	local FlowApiProvider2
	if FFlagAmpV2WizardSharedLauncher then
		FlowApiProvider2 = require(AmpV2Wizard.FlowApiProvider)
	else
		FlowApiProvider2 = FlowApiProvider
	end

	local ComponentRegistry2
	if FFlagAmpV2WizardSharedLauncher then
		ComponentRegistry2 = require(AmpV2Wizard.ComponentRegistry)
	else
		ComponentRegistry2 = ComponentRegistry
	end

	local api = data.api or FlowApiProvider2
	local registry = data.registry or ComponentRegistry2.default
	local surface = data.surface
	local target = data.target
	local flow = data.flow
	local extraProps = data.extraProps

	local availability, setAvailability = React.useState({
		available = false,
		isLoading = true,
	})

	local callback = React.useCallback(function()
		local buildEntrypointRequest2
		if FFlagAmpV2WizardSharedLauncher then
			buildEntrypointRequest2 = require(AmpV2Wizard.buildEntrypointRequest)
		else
			buildEntrypointRequest2 = buildEntrypointRequest
		end

		setAvailability({ available = false, isLoading = true })
		api.entrypoint(buildEntrypointRequest2(target, flow, surface, registry, extraProps))
			:andThen(function(p)
				setAvailability({
					available = fragmentHasEntry(p), -- inferred equivalent call
					isLoading = false,
					chosenFlow = if p.chosenFlow ~= "" then p.chosenFlow else nil,
				})
			end)
			:catch(function()
				setAvailability({ available = false, isLoading = false })
			end)
	end, { api, target, flow, surface, registry, extraProps })

	React.useEffect(function()
		callback()
	end, { callback })

	local onComplete = React.useCallback(function()
		callback()
	end, { callback })

	local ampUpsellLauncher = useAmpUpsellLauncher({
		surface = surface,
		registry = registry,
		api = api,
		onEvent = data.onEvent,
		onComplete = onComplete,
	})

	local start = React.useCallback(function()
		return ampUpsellLauncher({ target = target, flow = flow, extraProps = extraProps })
	end, { ampUpsellLauncher, target, flow, extraProps })

	return {
		availability = availability,
		start = start,
	}
end

return useAmpUpsell