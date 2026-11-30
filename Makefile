CC = gcc



CFLAGS = -Wall -Wextra



all: process_creation output_program simple_program



process_creation: process.c

	$(CC) $(CFLAGS) $< -o $@



output_program: file1.c file2.c

	$(CC) $(CFLAGS) file1.c file2.c -o $@



simple_program: role_of_loader.c

	$(CC) $(CFLAGS) $< -o $@



run: all

	@echo "fork:"

	./process_creation

	@echo "linker:"

	./output_program

	@echo "loader:"

	ldd ./simple_program

	./simple_program



