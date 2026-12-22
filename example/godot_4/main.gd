extends Node


@onready var notch_lbl: Label = $CanvasLayer/Center/VBoxContainer/NotchLbl
@onready var bottom_safe_inset_lbl: Label = $CanvasLayer/Center/VBoxContainer/BottomSafeInsetLbl
@onready var top_notch: ColorRect = $CanvasLayer/TopNotch


func _ready() -> void:
	Notch.init()
	
	var insets: Dictionary = Notch.get_safe_insets()
	var top: int = insets.top
	var bottom: int = insets.bottom

	notch_lbl.text = "Top Notch: " + str(top)
	bottom_safe_inset_lbl.text = "Bottom Safe Inset: " + str(bottom)
	top_notch.custom_minimum_size.y = top
