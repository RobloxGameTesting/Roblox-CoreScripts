local function createImmersiveChromeMachine(data, p)
	local now = p.now

	local debounce = true
	local count = 0
	local v
	local v2 = 0
	local v3 = true

	local v4 = false
	local lastForceShow = false
	local lastForceHide = false
	local now2 = now()
	local now3 = -math.huge

	local function applyShow(p2: string) -- 6 equivalent calls inferred from this helper
		if lastForceHide then
			return
		end

		count = 0
		now2 = now()
		if debounce then
			return
		end
		debounce = true
		p.setChromeVisible(true, p2)
	end

	local function applyHide(value: string?) -- 2 equivalent calls inferred from this helper
		if not debounce then
			return
		end
		debounce = false
		now3 = now()
		p.setChromeVisible(false, value or "advance")
	end

	local function canHideAfter(x: number): boolean -- 2 equivalent calls inferred from this helper
		if lastForceShow or not debounce then
			return false
		end
		if x < data.hideAfterAdvances then
			return false
		end

		if v4 and not v3 and not data.hideAwayFromPausedItem then
			return false
		end
		return now() - now2 >= data.shownDwellMs
	end

	local function tryHide() -- 1 equivalent call inferred from this helper
		if canHideAfter(count) then -- inferred equivalent call
			applyHide() -- inferred equivalent call
		end
	end

	local function setForceShow(forceShow: boolean)
		if forceShow == lastForceShow then
			return
		end
		lastForceShow = forceShow
		if lastForceShow then
			applyShow("force") -- inferred equivalent call
		end
	end

	local function setForceHide(forceHide: boolean)
		if forceHide == lastForceHide then
			return
		end
		lastForceHide = forceHide
		if lastForceHide then
			applyHide("force") -- inferred equivalent call
		else
			applyShow("reveal") -- inferred equivalent call
		end
	end

	local function setCount(count: number)
		v2 = count
	end

	local function onActiveUpdate(p: number, flag: boolean, flag2: boolean)
		local v5 = v
		if v5 == nil then
			v = p
			v3 = flag
			v4 = flag
			return
		end

		local difference = p - v5
		v = p

		if difference ~= 0 then
			if v2 > 0 and p >= v2 then
				applyShow("endOfFeed") -- inferred equivalent call
			elseif difference == 1 then
				count += 1
				tryHide() -- inferred equivalent call
			elseif difference < 0 then
				applyShow("reverse") -- inferred equivalent call
			else
				count = 0
			end

			v4 = false
			return
		end

		if flag2 then
			return
		end
		if flag then
			local v6 = not v3 and v4
			v3 = true
			v4 = true
			if v6 then
				now2 = now()
			end
			return
		end

		if not v3 then
			return
		end
		v3 = false
		if not v4 then
			return
		end

		if lastForceShow then
			return
		end
		if now() - now3 < data.hiddenCooldownMs then
			return
		end
		applyShow("pause") -- inferred equivalent call
	end

	local function reveal()
		applyShow("reveal") -- inferred equivalent call
	end

	return {
		onActiveUpdate = onActiveUpdate,
		setForceShow = setForceShow,
		setForceHide = setForceHide,
		setCount = setCount,
		reveal = reveal,
		willHideOnNextAdvance = function()
			local v5 = (v or 1) + 1
			if v2 > 0 and v5 >= v2 then
				return false
			end
			return canHideAfter(count + 1) -- inferred equivalent call
		end,
		isVisible = function()
			return debounce
		end,
	}
end

return createImmersiveChromeMachine