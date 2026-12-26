local TiltLoadingScreen = script:FindFirstAncestor("TiltLoadingScreen")
local parent = TiltLoadingScreen.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Motion = require(parent2.Motion)
local Types = require(parent.LoadingScreenMilestones.Types)
local ContentId = require(parent.LoadingScreenMilestones.Constants).ContentId

local RunService = game:GetService("RunService")

local FFlagLoadingScreenMilestones = require(parent2.SharedFlags).FFlagLoadingScreenMilestones
local FFlagTiltLoadingScreenEnterExitHold = require(parent2.SharedFlags).FFlagTiltLoadingScreenEnterExitHold

local Constants = require(TiltLoadingScreen.Constants)
local ANIMATION = Constants.ANIMATION
local LOCKUP = Constants.LOCKUP
local TILT_DEGREES = Constants.KEYART.TILT_DEGREES

local state = Motion.createState({
	keyart = 0,
	frame = 0,
	title = 0,
	creator = 0,
	verified = 0,
})

local function revealed(p, duration: number)
	return Motion.createState(p, { default = Motion.transition({ duration = duration }) })
end

local revealed2 = revealed({ keyart = 1 }, ANIMATION.artDur)
local revealed3 = revealed({ frame = 1 }, ANIMATION.artDur)
local revealed4 = revealed({ title = 1 }, ANIMATION.textDur)
local revealed5 = revealed({ creator = 1, verified = 1 }, ANIMATION.textDur)

local state2 = Motion.createState(
	{ keyart = 0, frame = 0, title = 0, creator = 0, verified = 0 },
	{
		default = Motion.transition({ duration = ANIMATION.closeDur }),
	}
)

local state3 = Motion.createState(
	{ keyart = 1, frame = 1, title = 1, creator = 1, verified = 1 },
	{
		default = Motion.transition({ duration = 0 }),
	}
)
local function clamp01(x: number): number -- 5 equivalent calls inferred from this helper
	return math.clamp(x, 0, 1)
end

local function scaleFromReveal(value: number): number
	return math.min(1, clamp01(value) * 0.5 + 0.5) -- inferred equivalent call
end

local function slideFromReveal(value: number, slide: number): UDim
	return UDim.new(0, (1 - clamp01(value)) * slide) -- inferred equivalent call
end

local Types2 = require(TiltLoadingScreen.Types)

local function useLoadingScreenAnimation(current)
	local motion, current2 = Motion.useMotion(state)
	local ref = React.useRef(current2)
	ref.current = current2

	local ref2 = if FFlagLoadingScreenMilestones then React.useRef({}) else nil

	local ref3 = if FFlagLoadingScreenMilestones then React.useRef(current.onContentRevealComplete) else nil
	if FFlagLoadingScreenMilestones then
		React.useLayoutEffect(function()
			if ref3 then
				ref3.current = current.onContentRevealComplete
			end
			return function()
				if ref3 then
					ref3.current = nil
				end
			end
		end, { current.onContentRevealComplete })
	end
	local ref4 = React.useRef(current)
	ref4.current = current

	local ref5 = React.useRef(current.onEnterComplete)
	ref5.current = current.onEnterComplete

	local ref6 = React.useRef({})

	local ref7 = React.useRef({
		timeline = false,
		cascade = false,
		title = false,
		creator = false,
		enterComplete = false,
	})
	local elapsed, setElapsed = React.useBinding(0)
	local shouldReduceMotion, setShouldReduceMotion = React.useBinding(current.reducedMotion)

	React.useEffect(function()
		setShouldReduceMotion(current.reducedMotion)
	end, { current.reducedMotion })

	local function cancelScheduled()
		for _, v in ref6.current do
			pcall(task.cancel, v)
		end
		ref6.current = {}
	end

	local function schedule(duration: number, callback) -- 5 equivalent calls inferred from this helper
		local thread = task.delay(duration, callback)
		table.insert(ref6.current, thread)
	end

	local function canAnimate(): boolean -- 4 equivalent calls inferred from this helper
		local current = ref4.current
		return not current.reducedMotion and not current.isDismissing
	end

	local function fireEnterComplete() -- 2 equivalent calls inferred from this helper
		if ref7.current.enterComplete then
			return
		end
		ref7.current.enterComplete = true
		if ref5.current then
			ref5.current()
		end
	end

	local function animateContentReveal(p, items)
		local ref8 = ref2
		local v = {}
		for _, item in items do
			ref8.current[item] = v
		end
		ref.current(p, {
			onAnimationComplete = function(p)
				if p ~= true or ref4.current.isDismissing then
					return
				end
				local current = if ref3 then ref3.current else nil
				if current then
					for _, item in items do
						if ref8.current[item] == v then
							current(item)
						end
					end
				end
			end,
		})
	end

	local function startCreator()
		if ref7.current.creator or not canAnimate() then -- inferred equivalent call
			return
		end
		ref7.current.creator = true
		if FFlagLoadingScreenMilestones then
			animateContentReveal(revealed5, { ContentId.Creator })
		else
			ref.current(revealed5)
		end
		if FFlagTiltLoadingScreenEnterExitHold then
			schedule(ANIMATION.textDur, fireEnterComplete) -- inferred equivalent call
		end
	end

	local function startTitle()
		if ref7.current.title or not ref4.current.contentReady or not canAnimate() then -- inferred equivalent call
			return
		end
		ref7.current.title = true
		if FFlagLoadingScreenMilestones then
			animateContentReveal(revealed4, { ContentId.Title })
		else
			ref.current(revealed4)
		end
		schedule(ANIMATION.titleDelay, startCreator) -- inferred equivalent call
	end

	local function startTimeline()
		if ref7.current.timeline or not canAnimate() then -- inferred equivalent call
			return
		end
		ref7.current.timeline = true
		if FFlagLoadingScreenMilestones then
			animateContentReveal(revealed2, { ContentId.Thumbnail })
		else
			ref.current(revealed2)
		end
		schedule(ANIMATION.artDelay, function() -- inferred equivalent call
			if canAnimate() then -- inferred equivalent call
				ref.current(revealed3)
			end
		end)
		schedule(ANIMATION.cascade, function() -- inferred equivalent call
			ref7.current.cascade = true
			startTitle()
		end)
		if FFlagTiltLoadingScreenEnterExitHold then
			schedule(ANIMATION.artDur, function() -- inferred equivalent call
				if not ref7.current.title then
					fireEnterComplete() -- inferred equivalent call
				end
			end)
		end
	end

	local function startExitTimeline() -- 1 equivalent call inferred from this helper
		ref.current(state2)
	end

	local function freeze()
		ref.current(Motion.createState({
			keyart = motion.keyart:getValue(),
			frame = motion.frame:getValue(),
			title = motion.title:getValue(),
			creator = motion.creator:getValue(),
			verified = motion.verified:getValue(),
		}, {
			default = Motion.transition({ duration = 0 }),
		}))
	end

	React.useEffect(function()
		if FFlagLoadingScreenMilestones and ref2 and (current.isDismissing or current.reducedMotion) then
			ref2.current = {}
		end
		if current.isDismissing then
			cancelScheduled()
			if current.reducedMotion then
				ref.current(state)
			else
				startExitTimeline() -- inferred equivalent call
			end
		elseif current.reducedMotion then
			cancelScheduled()
			ref7.current = { timeline = true, cascade = true, title = true, creator = true, enterComplete = false }
			if FFlagLoadingScreenMilestones then
				animateContentReveal(state3, { ContentId.Title, ContentId.Creator, ContentId.Thumbnail })
			else
				ref.current(state3)
			end
			if FFlagTiltLoadingScreenEnterExitHold then
				fireEnterComplete() -- inferred equivalent call
			end
		else
			startTimeline()
			if current.contentReady and ref7.current.cascade then
				startTitle()
			end
		end
	end, { current.contentReady, current.isDismissing, current.reducedMotion })

	React.useEffect(function()
		if current.reducedMotion or current.isDismissing then
			return
		end

		local startTime = os.clock()
		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			setElapsed(os.clock() - startTime)
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, { current.isDismissing, current.reducedMotion })

	React.useEffect(function()
		return function()
			if FFlagLoadingScreenMilestones and ref2 then
				ref2.current = {}
			end
			cancelScheduled()
			freeze()
		end
	end, {})

	local ref8 = React.useRef(nil)
	if ref8.current == nil then
		ref8.current = {
			keyart = {
				rotation = motion.keyart:map(function(value: number)
					return TILT_DEGREES * clamp01(value) -- inferred equivalent call
				end),

				sizeScale = motion.keyart:map(scaleFromReveal),
				coverTransparency = motion.keyart:map(clamp01),
			},
			frame = {
				rotation = React.joinBindings({
					reveal = motion.frame,
					elapsed = elapsed,
					shouldReduceMotion = shouldReduceMotion,
				}):map(function(data)
					local reveal = data.reveal
					local elapsed = data.elapsed
					local shouldReduceMotion = data.shouldReduceMotion
					local v = 0
					if not shouldReduceMotion then
						v = math.sin(elapsed * ANIMATION.wobbleSpeed * 2 * math.pi * 0.28 + 0.9)
							* ANIMATION.wobbleAngle
							* 1.4
							* clamp01(reveal) -- inferred equivalent call
					end
					return -TILT_DEGREES * reveal + v
				end),
				sizeScale = motion.frame:map(scaleFromReveal),
				groupTransparency = motion.frame:map(function(value: number)
					return math.min(1, (1 - clamp01(value)) * 2) -- inferred equivalent call
				end),
			},
			title = {
				reveal = motion.title,
				slide = motion.title:map(function(value: number)
					return slideFromReveal(value, LOCKUP.TITLE_SLIDE)
				end),
			},
			creator = {
				reveal = motion.creator,
				slide = motion.creator:map(function(value: number)
					return slideFromReveal(value, LOCKUP.SUB_SLIDE)
				end),
			},
			verified = { reveal = motion.verified },
		}
	end

	return ref8.current
end

return useLoadingScreenAnimation