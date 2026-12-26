local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local PendingActivationOnFocus = require(script.Parent.PendingActivationOnFocus)

local currentCurrent
local currentIdentity

local function useActivationOnFocus(flag: boolean, p, current, current2, current3, flag2: boolean?, p2: number?)
	local flag3 = current ~= nil
	local flag4 = flag2 == true
	local duration = if p2 ~= nil and p2 > 0 then p2 else nil

	local ref = React.useRef(current)
	local ref2 = React.useRef(current2)
	local ref3 = React.useRef(current3)
	ref.current = current
	ref2.current = current2
	ref3.current = current3

	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)

	React.useEffect(
		function()
			if not flag or not flag3 or not focusNavigation then
				return function() end
			end

			local owner = {}

			local function getIdentity() -- 2 equivalent calls inferred from this helper
				local current = ref3.current
				return if current then current() else nil
			end

			local function isAlreadyActivated(p, identity): boolean -- 2 equivalent calls inferred from this helper
				return not flag4 and currentCurrent == p and currentIdentity == identity
			end

			local function isOwnPendingActivation(): boolean -- 2 equivalent calls inferred from this helper
				local pendingActivationOnFocus = PendingActivationOnFocus.get()
				return pendingActivationOnFocus ~= nil and pendingActivationOnFocus.owner == owner
			end

			local function commitActivation(current, identity) -- 2 equivalent calls inferred from this helper
				if not flag4 then
					currentCurrent = current
					currentIdentity = identity
				end
				local refCurrent = ref.current
				if refCurrent then
					refCurrent()
				end
			end

			local result = focusNavigation.focusedGuiObject:subscribe(function(p3)
				local current = p.current
				local refCurrent = ref2.current
				local current4 = if refCurrent then refCurrent(current) else current
				if current4 ~= nil and p3 == current4 then
					PendingActivationOnFocus.cancel()
					local identity = if flag4 then nil else getIdentity() -- inferred equivalent call
					if isAlreadyActivated(current4, identity) then -- inferred equivalent call
						return
					end

					if duration == nil then
						commitActivation(current4, identity) -- inferred equivalent call
						return
					end

					local function activate() -- 1 equivalent call inferred from this helper
						local identity = getIdentity() -- inferred equivalent call
						if isAlreadyActivated(current4, identity) then -- inferred equivalent call
							return nil
						end
						commitActivation(current4, identity) -- inferred equivalent call
						return identity
					end
					PendingActivationOnFocus.set({
						owner = owner,
						thread = task.delay(duration, function()
							PendingActivationOnFocus.set(nil)
							activate() -- inferred equivalent call
						end),
						activate = activate,
					})
				elseif isOwnPendingActivation() then -- inferred equivalent call
					if p3 == nil then
						PendingActivationOnFocus.cancel()
						return
					end

					local pendingActivationOnFocus = PendingActivationOnFocus.get()
					task.defer(function()
						if PendingActivationOnFocus.get() == pendingActivationOnFocus then
							PendingActivationOnFocus.flush()
						end
					end)
				end
			end)

			return function()
				result:unsubscribe()
				if isOwnPendingActivation() then -- inferred equivalent call
					PendingActivationOnFocus.cancel()
				end
			end
		end,
		{
			flag,
			flag3,
			flag4,
			duration,
			focusNavigation,
			p,
		}
	)
end

return useActivationOnFocus