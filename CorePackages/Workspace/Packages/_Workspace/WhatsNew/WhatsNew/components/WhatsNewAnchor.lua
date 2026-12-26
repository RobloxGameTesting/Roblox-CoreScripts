local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local GetWhatsNewStore = require(WhatsNew.store.GetWhatsNewStore)

local View = Foundation.View

local function isGuiObjectReady(guiObject): boolean -- 1 equivalent call inferred from this helper
	local absoluteSize = guiObject.AbsoluteSize
	return absoluteSize.X > 0 and absoluteSize.Y > 0
end

local function WhatsNewAnchor(props)
	local whatsNewStore = GetWhatsNewStore()
	local anchorId = props.anchorId
	local ref = React.useRef(nil)

	local callback = React.useCallback(function(guiObject)
		if guiObject == nil then
			return
		end
		whatsNewStore.setAnchorReady(anchorId, isGuiObjectReady(guiObject), guiObject) -- inferred equivalent call
	end, { whatsNewStore, anchorId })

	local ref2 = React.useCallback(function(current)
		if current == nil then
			local refCurrent = ref.current
			ref.current = nil
			if refCurrent ~= nil then
				whatsNewStore.unregisterAnchor(anchorId, refCurrent)
			end
			return
		end
		ref.current = current
		whatsNewStore.registerAnchor(anchorId, current)
		if whatsNewStore.getAnchorRef(anchorId) == current then
			callback(current)
		end
	end, { whatsNewStore, anchorId, callback })

	React.useEffect(function()
		return function()
			whatsNewStore.unregisterAnchor(anchorId, ref.current)
		end
	end, { whatsNewStore, anchorId })

	local onAbsoluteSizeChanged = React.useCallback(function(p)
		callback(p)
	end, { callback })

	return React.createElement(View, {
		ref = ref2,
		tag = props.tag or "size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, props.children)
end

return React.memo(WhatsNewAnchor)