local list = {
	"ChinRaiser",
	"ChinRaiserUpperLip",
	"Corrugator",
	"EyesLookDown",
	"EyesLookLeft",
	"EyesLookRight",
	"EyesLookUp",
	"FlatPucker",
	"Funneler",
	"JawDrop",
	"JawLeft",
	"JawRight",
	"LeftBrowLowerer",
	"LeftCheekPuff",
	"LeftCheekRaiser",
	"LeftDimpler",
	"LeftEyeClosed",
	"LeftEyeUpperLidRaiser",
	"LeftInnerBrowRaiser",
	"LeftLipCornerDown",
	"LeftLipCornerPuller",
	"LeftLipStretcher",
	"LeftLowerLipDepressor",
	"LeftNoseWrinkler",
	"LeftOuterBrowRaiser",
	"LeftUpperLipRaiser",
	"LipPresser",
	"LipsTogether",
	"LowerLipSuck",
	"MouthLeft",
	"MouthRight",
	"Pucker",
	"RightBrowLowerer",
	"RightCheekPuff",
	"RightCheekRaiser",
	"RightDimpler",
	"RightEyeClosed",
	"RightEyeUpperLidRaiser",
	"RightInnerBrowRaiser",
	"RightLipCornerDown",
	"RightLipCornerPuller",
	"RightLipStretcher",
	"RightLowerLipDepressor",
	"RightNoseWrinkler",
	"RightOuterBrowRaiser",
	"RightUpperLipRaiser",
	"TongueDown",
	"TongueOut",
	"TongueUp",
	"UpperLipSuck",
}

local function storeFaceControls(faceControls)
	for _, item in list do
		local faceControl = faceControls[item]

		local faceControl2 = if type(faceControl) == "number" and faceControl ~= 0 then faceControl else nil
		faceControls:SetAttribute("Scene3DFace_" .. item, faceControl2)
	end
end

local function storeFaceExpressions(faceControls)
	if faceControls:IsA("FaceControls") then
		storeFaceControls(faceControls)
	end
	for _, faceControls2 in faceControls:GetDescendants() do
		if faceControls2:IsA("FaceControls") then
			storeFaceControls(faceControls2)
		end
	end
end

return {
	storeFaceExpressions = storeFaceExpressions,
	FACS_ATTRIBUTE_PREFIX = "Scene3DFace_",
	FACS_PROPERTIES = list,
}