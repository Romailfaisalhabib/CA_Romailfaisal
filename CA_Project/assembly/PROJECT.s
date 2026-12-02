# ==========================================
# INITIALIZATION
# ==========================================
    addi x7, x0, 4         # Shift amount
    lui  x2, 0x00002       # x2 = 0x2000
    srl  x2, x2, x7        # Stack pointer = 512

# ==========================================
# READ SWITCHES & CALL SORTING FUNCTION
# ==========================================
READ:
    lw   x10, 768(x0)      # Read 16-bit switches
    jal  x1, SORT          # Call bubble sort
    sw   x10, 512(x0)      # Display sorted array
    jal  x0, READ          # Repeat for new input

# ==========================================
# BUBBLE SORT FUNCTION
# ==========================================
SORT:
    addi x2, x2, -16       # Allocate array on stack
    addi x12, x2, 16       # End address of array
    add  x6, x12, x0       # Initialize pointer
    addi x28, x0, 15       # Mask = 00001111

# ==========================================
# EXTRACT FOUR NUMBERS FROM SWITCHES
# ==========================================
UNPACK:
    addi x6, x6, -4        # Move to previous word
    and  x5, x10, x28      # Extract lowest 4 bits
    sw   x5, 0(x6)         # Store element on stack
    srl  x10, x10, x7      # Shift right by 4 bits
    blt  x2, x6, UNPACK    # Repeat for 4 elements

# ==========================================
# BUBBLE SORT LOOPS
# ==========================================
    addi x11, x12, -4      # Last unsorted address

OUTER:
    add  x6, x2, x0        # Reset array pointer

INNER:
    lw   x5, 0(x6)         # Current element
    lw   x10, 4(x6)        # Next element
    blt  x5, x10, NEXT     # Skip if current < next

    sw   x10, 0(x6)        # Swap elements
    sw   x5, 4(x6)

NEXT:
    addi x6, x6, 4         # Move to next pair
    blt  x6, x11, INNER    # Continue inner loop

    addi x11, x11, -4      # Reduce unsorted portion
    blt  x2, x11, OUTER    # Continue outer loop

# ==========================================
# COMBINE SORTED ARRAY INTO 16 BITS
# ==========================================
    addi x10, x0, 0        # Clear result

PACK:
    lw   x5, 0(x11)        # Read sorted element
    sll  x10, x10, x7      # Shift result left
    or   x10, x10, x5      # Append element
    addi x11, x11, 4       # Move to next element
    blt  x11, x12, PACK    # Repeat for all elements

# ==========================================
# RESTORE STACK & RETURN
# ==========================================
    addi x2, x2, 16        # Restore stack pointer
    jalr x0, 0(x1)         # Return to caller