
# hacked up by SvOlli
# released as public domain

LDFLAGS += -lm

.PHONY: all install clean

all: sinegen

sinegen: sinegen.c
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)

install: sinegen
	install -s -D -m 0755 $< ../../usr/bin/$<

clean:
	rm -f sinegen *.o

