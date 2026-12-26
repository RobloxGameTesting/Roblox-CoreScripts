local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local React = require(parent.React)

local FFlagSduiProgressiveScrollMathFix = require(SduiSharedContent.Flags.FFlagSduiProgressiveScrollMathFix)

local function itemCountForRowCap(current, p: number) -- 3 equivalent calls inferred from this helper
	if p <= 0 then
		return 0
	end
	local sum = 0
	for k, item in current do
		sum += if item > 0 then item else 1
		if sum >= p then
			return k
		end
	end
	return #current
end

local function rowCountsEqual(current, current2): boolean -- 1 equivalent call inferred from this helper
	if current == current2 then
		return true
	end
	if #current ~= #current2 then
		return false
	end
	for i = 1, #current do
		if current[i] ~= current2[i] then
			return false
		end
	end
	return true
end

local function useProgressiveItemCapOnScroll(current, p: number, p2: number, p3, p4, p5: number, p6: number)
	local clamped = math.max(0, p)
	local clamped2 = math.max(1, p2)

	local sum = 0
	for _, v in current do
		sum += if v > 0 then v else 1
	end
	local current2 = #current

	local state, setState = React.useState(clamped)
	local ref = if FFlagSduiProgressiveScrollMathFix then React.useRef(0) else nil
	local ref2 = if FFlagSduiProgressiveScrollMathFix then React.useRef(false) else nil

	local ref3 = if FFlagSduiProgressiveScrollMathFix then React.useRef(current) else nil

	local current3 = itemCountForRowCap(current, math.min(state, sum)) -- inferred equivalent call

	if FFlagSduiProgressiveScrollMathFix and current2 > 0 then
		if ref.current > current2 then
			ref.current = current2
		end
		if current3 < ref.current then
			current3 = ref.current
		else
			ref.current = current3
		end
	end
	local flag = current3 < current2

	local ref4 = React.useRef(nil)

	local ref5 = React.useRef(nil)

	React.useEffect(
		function()
			local flag2

			if FFlagSduiProgressiveScrollMathFix and not rowCountsEqual(ref3.current, current) then -- inferred equivalent call
				ref3.current = current

				if ref4.current ~= nil then
					ref4.current = nil
					ref5.current = nil
					flag2 = true
				end
			end

			local current4 = if p3 then p3.current else nil
			if not flag or current4 == nil then
				return nil
			end

			local flag3 = false

			local function readContentHeight() -- 3 equivalent calls inferred from this helper
				local current = if p4 then p4.current else nil
				if current == nil then
					return nil
				end
				return current.AbsoluteContentSize.Y
			end

			local y
			local y2
			local y3
			if FFlagSduiProgressiveScrollMathFix then
				y = current4.AbsoluteCanvasSize.Y
				y2 = current4.AbsoluteWindowSize.Y
				local current5 = if p4 then p4.current else nil
				y3 = if current5 ~= nil then current5.AbsoluteContentSize.Y else nil
			end

			local function showNextBatch() -- 2 equivalent calls inferred from this helper
				if FFlagSduiProgressiveScrollMathFix then
					ref5.current = y3 or y
				else
					ref5.current = readContentHeight() or current4.AbsoluteCanvasSize.Y -- inferred equivalent call
				end

				local current5 = if FFlagSduiProgressiveScrollMathFix then ref.current else nil

				setState(function(x: number): number
					if FFlagSduiProgressiveScrollMathFix then
						local itemCountForRowCap2 = itemCountForRowCap(current, math.min(x, sum)) -- inferred equivalent call

						local count = math.min(#current, math.max(itemCountForRowCap2, current5))

						local v = if itemCountForRowCap2 < current5 then clamped2 else 1
						local sum2 = 0
						for i = 1, count do
							local entry = current[i]
							sum2 += if entry > 0 then entry else 1
						end
						return math.max(x + clamped2, sum2 + v)
					end
					local count = itemCountForRowCap(current, math.min(x, sum)) -- inferred equivalent call
					local sum2 = 0
					for i = 1, count do
						local entry = current[i]
						sum2 += if entry > 0 then entry else 1
					end
					return math.max(x + clamped2, sum2 + 1)
				end)
			end

			local function showNextBatchIfNearEnd()
				if flag3 then
					return
				end
				if FFlagSduiProgressiveScrollMathFix then
					ref2.current = true
				end

				local y4 = current4.CanvasPosition.Y
				local y5, y6, v

				if FFlagSduiProgressiveScrollMathFix then
					y5 = y
					y6 = y2
					v = y3 or y5

					if v <= 0 then
						return
					end
				else
					y5 = current4.AbsoluteCanvasSize.Y
					y6 = current4.AbsoluteWindowSize.Y
					v = readContentHeight() or y5 -- inferred equivalent call
				end
				local current = ref5.current
				if current ~= nil and v == current then
					return
				end

				if y5 - y6 - y4 > math.max(0, p5) then
					return
				end

				local refCurrent = ref4.current
				if refCurrent ~= nil and y4 <= refCurrent then
					return
				end

				if FFlagSduiProgressiveScrollMathFix then
					ref2.current = false
				end
				ref4.current = y4
				showNextBatch() -- inferred equivalent call
			end

			local function decideUnderfill() -- 1 equivalent call inferred from this helper
				if flag3 then
					return
				end

				local current
				if FFlagSduiProgressiveScrollMathFix then
					current = y3
				else
					current = readContentHeight() -- inferred equivalent call
				end

				if current == nil or current <= 0 then
					return
				end

				local y = if FFlagSduiProgressiveScrollMathFix then y2 else current4.AbsoluteWindowSize.Y
				if current >= y then
					return
				end

				local refCurrent = ref5.current
				if refCurrent ~= nil and current == refCurrent then
					return
				end

				ref5.current = current
				showNextBatch() -- inferred equivalent call
			end

			local thread
			local function scheduleUnderfillDecision() -- 4 equivalent calls inferred from this helper
				if thread then
					task.cancel(thread)
				end
				thread = task.delay(p6 / 1000, function()
					thread = nil
					if not flag3 then
						decideUnderfill() -- inferred equivalent call
					end
				end)
			end

			local connections

			if FFlagSduiProgressiveScrollMathFix then
				connections = {
					current4:GetPropertyChangedSignal("CanvasPosition"):Connect(showNextBatchIfNearEnd),
					current4:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
						y = current4.AbsoluteCanvasSize.Y

						if ref2.current then
							showNextBatchIfNearEnd()
						end
						scheduleUnderfillDecision() -- inferred equivalent call
					end),
					current4:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
						y2 = current4.AbsoluteWindowSize.Y
						local current = ref4.current

						if current ~= nil and current > y - y2 then
							ref4.current = nil
							ref5.current = nil
							showNextBatchIfNearEnd()
						end
						scheduleUnderfillDecision() -- inferred equivalent call
					end),
				}
				local current5 = p4 and p4.current
				if current5 ~= nil then
					table.insert(
						connections,
						current5:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
							y3 = current5.AbsoluteContentSize.Y
							if ref2.current then
								showNextBatchIfNearEnd()
							end
							scheduleUnderfillDecision() -- inferred equivalent call
						end)
					)
				end
			else
				connections = {
					current4:GetPropertyChangedSignal("CanvasPosition"):Connect(showNextBatchIfNearEnd),
					current4:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(scheduleUnderfillDecision),
				}
				if p4 ~= nil and p4.current ~= nil then
					table.insert(
						connections,
						p4.current:GetPropertyChangedSignal("AbsoluteContentSize")
							:Connect(scheduleUnderfillDecision)
					)
				end
			end
			scheduleUnderfillDecision() -- inferred equivalent call

			if FFlagSduiProgressiveScrollMathFix and (flag2 or ref2.current) then
				showNextBatchIfNearEnd()
			end

			return function()
				flag3 = true
				if thread then
					task.cancel(thread)
				end
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			flag,
			clamped2,
			sum,
			p3,
			p4,
			p5,
			current,
			p6,
		}
	)

	return current3, flag
end

return useProgressiveItemCapOnScroll