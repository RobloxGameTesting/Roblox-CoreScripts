local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)

local FIntScanFrequencyInExperienceShop = require(InExperienceShop.Flags.FIntScanFrequencyInExperienceShop)
local isShopInstanceVisible = require(script.Parent.isShopInstanceVisible)

local function ShopImpressionsDetector(data)
	local ref = React.useRef(true)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local scanDebounceSeconds = data.scanDebounceSeconds or FIntScanFrequencyInExperienceShop

	local callback = React.useCallback(function()
		if data.getViewPortBounds then
			return data.getViewPortBounds()
		end
		return data.viewPortBounds
	end, { data.getViewPortBounds, data.viewPortBounds })

	local callback2 = React.useCallback(
		function()
			if not ref.current then
				return
			end

			if data.pageFilter and not data.pageFilter(nil) then
				return
			end

			local result = callback()
			if result == nil then
				return
			end

			local current = data.parentRef and data.parentRef.current
			if not current or not isShopInstanceVisible(current, result) then
				return
			end

			ref2.current = tick()
			local guiObjects = {}
			local collectObjectsFunc = data.collectObjectsFunc

			local guiObjects2
			if collectObjectsFunc then
				guiObjects2 = collectObjectsFunc(current)
			else
				guiObjects2 = current:GetChildren()
			end

			for _, guiObject in guiObjects2 do
				if
					guiObject:IsA("GuiObject")
					and isShopInstanceVisible(guiObject, result)
					and (data.filterImpressionFunc == nil or data.filterImpressionFunc(guiObject))
				then
					table.insert(guiObjects, guiObject)
				end
			end

			if #guiObjects > 0 then
				data.onImpressionsDetected(guiObjects)
			end
		end,
		{
			data.parentRef,
			data.pageFilter,
			data.collectObjectsFunc,
			data.filterImpressionFunc,
			data.onImpressionsDetected,
			callback,
		}
	)

	local callback3 = React.useCallback(function()
		if not ref.current then
			return
		end

		if ref3.current ~= nil then
			return
		end

		if not data.parentRef or not data.parentRef.current then
			return
		end

		local timeLeft = 0
		local current = ref2.current
		if current ~= nil then
			local current2 = current + scanDebounceSeconds
			ref3.current = current2
			timeLeft = current2 - tick()
		end

		if timeLeft > 0 then
			task.delay(timeLeft, function()
				if not ref.current then
					return
				end
				if ref3.current ~= nil and tick() > ref3.current then
					ref3.current = nil
					callback2()
				end
			end)
		else
			ref3.current = nil
			callback2()
		end
	end, { data.parentRef, scanDebounceSeconds, callback2 })

	React.useEffect(function()
		ref.current = true
		callback3()

		local onRequestImpressionsSignalConnection = data.onRequestImpressionsSignal:connect(function()
			callback3()
		end)

		return function()
			ref.current = false
			onRequestImpressionsSignalConnection:disconnect()
		end
	end, { data.onRequestImpressionsSignal, callback3 })

	React.useEffect(function()
		callback3()
	end, { callback, callback3 })

	return nil
end

return ShopImpressionsDetector