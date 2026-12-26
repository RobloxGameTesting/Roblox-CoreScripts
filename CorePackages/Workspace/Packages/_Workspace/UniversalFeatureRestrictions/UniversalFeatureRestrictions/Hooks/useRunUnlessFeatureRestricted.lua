local UniversalFeatureRestrictions = script:FindFirstAncestor("UniversalFeatureRestrictions")
local parent = UniversalFeatureRestrictions.Parent

local React = require(parent.React)

local AbuseVector = require(UniversalFeatureRestrictions.Common.AbuseVector)
local runUnlessFeatureRestricted = require(UniversalFeatureRestrictions.Utils.runUnlessFeatureRestricted)
local showFeatureRestrictionDirect = require(UniversalFeatureRestrictions.Utils.showFeatureRestrictionDirect)

local function useRunUnlessFeatureRestricted(p)
	local state, setState = React.useState("Settled")
	local ref = React.useRef(false)
	local ref2 = React.useRef(true)

	React.useEffect(function()
		ref2.current = true
		return function()
			ref2.current = false
		end
	end, {})

	local callback = React.useCallback(function(data)
		if ref.current then
			return
		end
		ref.current = true

		local onRestricted = data.onRestricted
		runUnlessFeatureRestricted(p, {
			onProceed = function(p)
				if ref2.current then
					data.onProceed(p)
				end
			end,
			onRestricted = function(p)
				if ref2.current and onRestricted then
					onRestricted(p)
				end
			end,
			dialogOptions = data.dialogOptions,
			timeoutSeconds = data.timeoutSeconds,
			onPhaseChanged = function(kind: string)
				if kind == "Settled" then
					ref.current = false
				end
				if ref2.current then
					setState(kind)
				end
			end,
		})
	end, { p })

	return callback, state == "Checking" or state == "Acknowledging"
end

return useRunUnlessFeatureRestricted