#Linux 

#CC=arm-none-eabi-gcc
#OBJ_TOOL= arm-none-eabi-objcopy
#CC      = arm-none-eabi-gcc
#AS      = arm-none-eabi-gcc
#OBJCOPY = arm-none-eabi-objcopy

TARGET = main
#Thay doi duong dan tuy vao phan arm-none-eabi ở đâu
CC_DIR := G:/Embedded/Makefiile_Embedded/GNU_Make/GNU_Arm_ToolChain/10_2021_10

CC      = $(CC_DIR)/bin/arm-none-eabi-gcc
AS      = $(CC_DIR)/bin/arm-none-eabi-gcc
OBJCOPY = $(CC_DIR)/arm-none-eabi-objcopy.exe

SRC_DIRS = User/src \
		  Startup \
		  Driver/GPIO/src \
		  Driver/RCC/src \

SRC_FILES +=$(foreach SRC_DIRS,$(SRC_DIRS),$(wildcard $(SRC_DIRS)/*))

INC_DIRS = User/inc \
			  Startup \
			  Driver/GPIO/inc \
			  Driver/RCC/inc \

INC_FILES +=$(foreach INC_DIRS,$(INC_DIRS),$(wildcard $(INC_DIRS)/*))
INC_DIR_OPT = $(foreach INC_DIRS,$(INC_DIRS),-I$(INC_DIRS))

PATH_OUTPUT = Output

LD_File = Linker/linker.ld

CHIP=cortex-m3

CCFLAGS= -c -mcpu=$(CHIP) -mthumb -std=gnu11 -O0 $(INC_DIR_OPT)

vpath %.c $(SRC_DIRS)

OBJ_FILE := $(notdir $(SRC_FILES))
OBJ_FILE := $(subst .c,.o,$(OBJ_FILE))
PATH_OBJ := $(foreach OBJ_FILE,$(OBJ_FILE),$(PATH_OUTPUT)/$(OBJ_FILE))

LDFLAGS= -nostdlib -T $(LD_File) -Wl,-Map=$(PATH_OUTPUT)/$(TARGET).map

build: $(PATH_OUTPUT)/$(TARGET).bin

$(PATH_OUTPUT)/%.o: %.c
	$(CC) $(CCFLAGS) -c $< -o $@
$(PATH_OUTPUT)/$(TARGET).elf: $(PATH_OBJ)
	$(CC) $(LDFLAGS) -o $@ $^
$(PATH_OUTPUT)/$(TARGET).bin:$(PATH_OUTPUT)/$(TARGET).elf
	$(OBJCOPY) -O binary "$^" "$@"
#Linux 
#$(PATH_OUTPUT)/GPIO.hex:$(PATH_OUTPUT)/GPIO.elf
#	$(OBJ_TOOL) -O ihex "$^" "$@"
flash: $(PATH_OUTPUT)/$(TARGET).bin
	./STM32_ST-LINK_Utility/ST-LINK_Utility/ST-LINK_CLI.exe -ME
	./STM32_ST-LINK_Utility/ST-LINK_Utility/ST-LINK_CLI.exe -p "$(PATH_OUTPUT)/$(TARGET).bin" 0x08000000
	./STM32_ST-LINK_Utility/ST-LINK_Utility/ST-LINK_CLI.exe -rst
# Linux:
#flash:$(PATH_OUTPUT)/$(TARGET).bin
	# st-flash write "./$(PATH_OUTPUT)/$(TARGET).bin" 0.08000000
clean:
	rm -f $(PATH_OUTPUT)/*
print-%:
	@echo $($(subst print-,,$@))
