#include "esp_log.h"

const char* bl_ver = "1.0.0";

void bootloader_hooks_include(void){
}

void bootloader_before_init(void){
	ESP_LOGI("QUIETOS_BL", "Bootloader started (BEFORE_INIT). v.%s", bl_ver);
}

void bootloader_after_init(void){
	ESP_LOGI("QUIETOS_BL", "Bootloader started (AFTER_INIT). v.%s", bl_ver);
}