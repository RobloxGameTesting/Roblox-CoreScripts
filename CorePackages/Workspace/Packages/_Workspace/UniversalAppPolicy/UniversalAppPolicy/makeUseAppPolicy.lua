local parent = script.Parent
local parent2 = parent.Parent
local PolicyProvider = require(parent2.PolicyProvider)
local Logger = PolicyProvider.Logger
local React = require(parent2.React)
local Cryo = require(parent2.Cryo)
local PolicyTypes = require(script.Parent.PolicyTypes)

local defineFastFlag = game:DefineFastFlag("UniversalAppPolicySkipUnchangedPolicy2", false)

local function sameValues(current, p): boolean -- 1 equivalent call inferred from this helper
	if current.n ~= p.n then
		return false
	end
	for i = 1, current.n do
		if current[i] ~= p[i] then
			return false
		end
	end
	return true
end

local function mergePolicies(p, presentationPolicy)
	local v = {}

	for _, item in ipairs(presentationPolicy) do
		v = Cryo.Dictionary.join(v, item(p))
	end

	return v
end

return function(p)
	assert(p, "expected getPolicyImpl")

	local function useAppPolicy(current)
		local appPolicy = React.useContext(PolicyProvider.AppPolicyContext)
		assert(appPolicy, "Not a descendent of PolicyProvider")

		local function getInitialPolicy()
			if appPolicy.staticExternalPolicy then
				return mergePolicies(appPolicy.staticExternalPolicy, appPolicy.presentationPolicy)
			end

			local result = p.read()
			if result then
				return mergePolicies(result, appPolicy.presentationPolicy)
			end

			Logger:trace("No app policy data available")
			return mergePolicies({}, appPolicy.presentationPolicy)
		end

		local state, setState = React.useState(getInitialPolicy)

		local ref
		local ref2
		local ref3
		if defineFastFlag then
			ref = React.useRef(current)
			assert(ref, "latestMapPolicies")
			ref.current = current
			ref2 = React.useRef(state)
			ref3 = React.useRef(nil)
		end

		React.useEffect(function()
			local connection
			if not appPolicy.staticExternalPolicy then
				connection = p.onPolicyChanged(function(p)
					Logger:trace("Received policy update")

					if defineFastFlag and ref and ref2 and ref3 then
						local current = mergePolicies(p, appPolicy.presentationPolicy)
						ref2.current = current
						local refCurrent = ref3.current
						if refCurrent == nil or not sameValues(refCurrent, table.pack(ref.current(current))) then -- inferred equivalent call
							setState(current)
						end
					else
						setState(mergePolicies(p, appPolicy.presentationPolicy))
					end
				end)
			end

			return function()
				if connection then
					connection:Disconnect()
				end
			end
		end, { appPolicy })

		if defineFastFlag and ref2 and ref3 then
			local current2 = table.pack(current(ref2.current))
			ref3.current = current2

			local Unpack = table.unpack
			return Unpack(current2, 1, current2.n)
		end
		return current(state)
	end

	return useAppPolicy
end