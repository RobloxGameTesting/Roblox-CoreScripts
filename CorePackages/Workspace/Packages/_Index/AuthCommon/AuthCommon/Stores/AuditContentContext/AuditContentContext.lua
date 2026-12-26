local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)

local Cryo = require(parent.Cryo)

local GetFFlagEnableAuditSystem = require(AuthCommon.Flags.GetFFlagEnableAuditSystem)

local useState = React.useState
local useMemo = React.useMemo
local useContext = React.useContext
local useCallback = React.useCallback
local useEffect = React.useEffect

local context = React.createContext({
	capturedAuditContent = {},
	additionalAuditContent = {},
	setCapturedAuditContentItem = function() end,
	removeCapturedAuditContentItem = function() end,
	setAdditionalAuditContentItem = function() end,
	removeAdditionalAuditContentItem = function() end,
})

local function AuditContentProvider(props)
	local capturedAuditContent, setCapturedAuditContent = useState({})
	local additionalAuditContent, setAdditionalAuditContent = useState({})

	local setCapturedAuditContentItem = useCallback(function(key: string, p)
		setCapturedAuditContent(function(p2)
			local joined = Cryo.Dictionary.join(p2, { [key] = p })
			return joined
		end)
	end, { setCapturedAuditContent })

	local removeCapturedAuditContentItem = useCallback(function(key: string)
		setCapturedAuditContent(function(p)
			local joined = Cryo.Dictionary.join(p, { [key] = Cryo.None })
			return joined
		end)
	end, { setCapturedAuditContent })

	local setAdditionalAuditContentItem = useCallback(function(key: string, p: string)
		setAdditionalAuditContent(function(p2)
			return Cryo.Dictionary.join(p2, { [key] = p })
		end)
	end, { setAdditionalAuditContent })

	local removeAdditionalAuditContentItem = useCallback(function(key: string)
		setAdditionalAuditContent(function(p)
			return Cryo.Dictionary.join(p, { [key] = Cryo.None })
		end)
	end, { setAdditionalAuditContent })

	local value = useMemo(function()
		return {
			capturedAuditContent = capturedAuditContent,
			additionalAuditContent = additionalAuditContent,
			setCapturedAuditContentItem = setCapturedAuditContentItem,
			removeCapturedAuditContentItem = removeCapturedAuditContentItem,
			setAdditionalAuditContentItem = setAdditionalAuditContentItem,
			removeAdditionalAuditContentItem = removeAdditionalAuditContentItem,
		}
	end, { capturedAuditContent, additionalAuditContent })

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function useCapturedAuditContent(p: string?, p2)
	local context2 = useContext(context)

	useEffect(function()
		if not GetFFlagEnableAuditSystem() then
			return
		end

		if not p or not p2 then
			return
		end

		context2.setCapturedAuditContentItem(p, p2)
	end, { p, p2 })

	useEffect(function()
		return function()
			if not GetFFlagEnableAuditSystem() then
				return
			end

			if p then
				context2.removeCapturedAuditContentItem(p)
			end
		end
	end, { p })
end

local function useAdditionalAuditContent(p: string?, p2: string?)
	local context2 = useContext(context)

	useEffect(function()
		if not GetFFlagEnableAuditSystem() then
			return
		end

		if not p or not p2 then
			return
		end

		context2.setAdditionalAuditContentItem(p, p2)
	end, { p, p2 })

	useEffect(function()
		return function()
			if not GetFFlagEnableAuditSystem() then
				return
			end

			if p then
				context2.removeAdditionalAuditContentItem(p)
			end
		end
	end, { p })
end

local function useAuditContentContext()
	local context2 = useContext(context)

	return {
		capturedAuditContent = context2.capturedAuditContent,
		additionalAuditContent = context2.additionalAuditContent,
		setCapturedAuditContentItem = context2.setCapturedAuditContentItem,
		removeCapturedAuditContentItem = context2.removeCapturedAuditContentItem,
		setAdditionalAuditContentItem = context2.setAdditionalAuditContentItem,
		removeAdditionalAuditContentItem = context2.removeAdditionalAuditContentItem,
	}
end

return {
	Context = context,
	Provider = AuditContentProvider,
	useCapturedAuditContent = useCapturedAuditContent,
	useAdditionalAuditContent = useAdditionalAuditContent,
	useAuditContentContext = useAuditContentContext,
}