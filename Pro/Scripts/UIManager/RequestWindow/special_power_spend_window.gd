class_name SpecialPowerSpendWindow
extends BaseRequestWindow

func _on_button_special_button_down() -> void:
	decision_made.emit({
		"first":true,
		})

func _on_button_normal_button_down() -> void:
	decision_made.emit({
		"first":false,
		})
