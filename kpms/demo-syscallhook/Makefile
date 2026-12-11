ifndef TARGET_COMPILE
    $(error TARGET_COMPILE not set)
endif

ifndef KP_DIR
    KP_DIR = ../..
endif


CC = $(TARGET_COMPILE)gcc

# KPMs can only link against symbols exported by kpimg (kf_*, kp_*); stop the
# compiler from turning loops into implicit memcpy/memset calls.
CFLAGS += -fno-builtin
CFLAGS += $(shell $(CC) -fno-tree-loop-distribute-patterns -E -x c /dev/null -o /dev/null >/dev/null 2>&1 && echo -fno-tree-loop-distribute-patterns)
LD = $(TARGET_COMPILE)ld

INCLUDE_DIRS := . include patch/include linux/include linux/arch/arm64/include linux/tools/arch/arm64/include

INCLUDE_FLAGS := $(foreach dir,$(INCLUDE_DIRS),-I$(KP_DIR)/kernel/$(dir))

objs := syscallhook.o

all: syscallhook.kpm

syscallhook.kpm: ${objs}
	${CC} -r -o $@ $^

%.o: %.c
	${CC} $(CFLAGS) $(INCLUDE_FLAGS) -c -O2 -o $@ $<

.PHONY: clean
clean:
	rm -rf *.kpm
	find . -name "*.o" | xargs rm -f