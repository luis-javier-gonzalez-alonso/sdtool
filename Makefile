#Copyright (c) 2014-2017, Bertold Van den Bergh (vandenbergh@bertold.org)
#All rights reserved.
#This work has been developed to support research funded by
#"Fund for Scientific Research, Flanders" (F.W.O.-Vlaanderen).
#
#Redistribution and use in source and binary forms, with or without
#modification, are permitted provided that the following conditions are met:
#    * Redistributions of source code must retain the above copyright
#      notice, this list of conditions and the following disclaimer.
#    * Redistributions in binary form must reproduce the above copyright
#      notice, this list of conditions and the following disclaimer in the
#      documentation and/or other materials provided with the distribution.
#    * Neither the name of the author nor the
#      names of its contributors may be used to endorse or promote products
#      derived from this software without specific prior written permission.
#
#THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
#ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
#WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
#DISCLAIMED. IN NO EVENT SHALL THE AUTHOR OR DISTRIBUTOR BE LIABLE FOR ANY
#DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
#(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
#LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
#ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
#(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
#SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.


CCARCH=
CC=$(CCARCH)gcc
STRIP=$(CCARCH)strip

EXTRA_CFLAGS=
EXTRA_LDFLAGS=
CFLAGS=-c -Wall -Werror $(EXTRA_CFLAGS)
LDFLAGS=$(EXTRA_LDFLAGS)

DOCKER?=docker
ALPINE_IMAGE?=alpine:3.21
DIST_DIR?=dist

EXECUTABLE=sdtool
INCLUDES=sd.h sdlinux.h
SOURCES=main.c sdcmd.c crc.c

OBJECTS_OBJ=$(addprefix obj/,$(SOURCES:.c=.o))
INCLUDES_SRC=$(addprefix src/,$(INCLUDES))
SOURCES_SRC=$(addprefix src/,$(SOURCES))

.PHONY: all clean nice linux-arm64

all: $(EXECUTABLE)
	
$(EXECUTABLE): $(OBJECTS_OBJ)
	$(CC) $(LDFLAGS) $(OBJECTS_OBJ) -o $@
	$(STRIP) $@
	

obj/%.o: src/%.c $(INCLUDES_SRC)
	@mkdir -p obj/
	$(CC) $(CFLAGS) $< -o $@

clean:
	rm -f $(OBJECTS_OBJ) $(EXECUTABLE)
	rm -rf obj/ bak/ $(DIST_DIR)/

linux-arm64:
	@if ! $(DOCKER) info >/dev/null 2>&1; then \
		echo "[-] Docker daemon is not running. On macOS with Colima, start it with: colima start" >&2; \
		exit 1; \
	fi
	@mkdir -p $(DIST_DIR)
	$(DOCKER) run --rm --platform linux/arm64 \
		-v "$(CURDIR):/src:ro" \
		-v "$(CURDIR)/$(DIST_DIR):/out" \
		$(ALPINE_IMAGE) sh -eu -c '\
			apk add --no-cache gcc musl-dev linux-headers make; \
			cp -r /src/Makefile /src/src /tmp/; \
			cd /tmp; \
			make EXTRA_CFLAGS="-O2" EXTRA_LDFLAGS="-static"; \
			cp /tmp/$(EXECUTABLE) /out/$(EXECUTABLE)-linux-arm64; \
			chown "$$(stat -c %u:%g /out)" /out/$(EXECUTABLE)-linux-arm64 2>/dev/null || true'
	@echo "[+] Built $(DIST_DIR)/$(EXECUTABLE)-linux-arm64"
	@file "$(DIST_DIR)/$(EXECUTABLE)-linux-arm64"

nice:
	mkdir -p bak/
	touch $(addsuffix .orig,$(INCLUDES_SRC))
	touch $(addsuffix .orig,$(SOURCES_SRC))
	astyle --style=k/r --indent=spaces=4 --indent-cases --indent-switches  $(INCLUDES_SRC) $(SOURCES_SRC)
	mv $(addsuffix .orig,$(INCLUDES_SRC)) bak/
	mv $(addsuffix .orig,$(SOURCES_SRC)) bak/
