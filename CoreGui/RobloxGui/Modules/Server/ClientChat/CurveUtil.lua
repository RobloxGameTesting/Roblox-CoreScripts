local CurveUtil = {}

function CurveUtil:Expt(p, p2, p3, p4)
	if math.abs(p2 - p) < 0.01 then
		return p2
	end

	local expty = CurveUtil:Expty(p, p2, p3, p4)

	local product = (p2 - p) * expty
	return p + product
end

function CurveUtil:Expty(_, _, p: number, p2): number
	return 1 - math.exp(-(-math.log(1 - p)) * p2)
end

function CurveUtil:Sign(p: number): number
	if p > 0 then
		return 1
	elseif p < 0 then
		return -1
	end
	return 0
end

function CurveUtil:BezierValForT(p, p2, p3, p4, t)
	local product = (1 - t) * (1 - t) * (1 - t)
	local product2 = 3 * t * (1 - t) * (1 - t)
	local product3 = 3 * t * t * (1 - t)
	local product4 = t * t * t
	return product * p + product2 * p2 + product3 * p3 + product4 * p4
end

CurveUtil._BezierPt2ForT = { x = 0, y = 0 }
function CurveUtil:BezierPt2ForT(p, p2, p3, p4, p5, p6, p7, p8, t)
	CurveUtil._BezierPt2ForT.x = CurveUtil:BezierValForT(p, p3, p5, p7, t)
	CurveUtil._BezierPt2ForT.y = CurveUtil:BezierValForT(p2, p4, p6, p8, t)
	return CurveUtil._BezierPt2ForT
end

function CurveUtil:YForPointOf2PtLine(vector, vector_2, p)
	local ratio = (vector.y - vector_2.y) / (vector.x - vector_2.x)

	local difference = vector.y - ratio * vector.x
	return ratio * p + difference
end

function CurveUtil:DeltaTimeToTimescale(p)
	return p / (1 / 60)
end

function CurveUtil:SecondsToTick(dt)
	return 1 / 60 / dt
end

function CurveUtil:ExptValueInSeconds(seconds, p, p2): number
	return 1 - math.pow(seconds / p, 1 / (60 * p2))
end

function CurveUtil:NormalizedDefaultExptValueInSeconds(seconds)
	return self:ExptValueInSeconds(0.01, 1, seconds)
end

return CurveUtil