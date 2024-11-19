/* Physical memory allocator, for user processes, */
/* kernel stacks, page-table pages, */
/* and pipe buffers. Allocates whole 4096-byte pages. */

#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "riscv.h"
#include "defs.h"

/* CMPT 332 GROUP 70 Change, Fall 2024 */
#define MAX_PAGES ((PHYSTOP - KERNBASE) / PGSIZE)

struct {
  int page_ref_count[MAX_PAGES];
  int numFreePages;
} kern;

void freerange(void *pa_start, void *pa_end);

extern char end[]; /* first address after kernel. */
                   /* defined by kernel.ld. */

struct run {
  struct run *next;
};

struct {
  struct spinlock lock;
  struct run *freelist;
} kmem;

void
kinit()
{
  initlock(&kmem.lock, "kmem");
  kmem.freelist = 0;
  kern.numFreePages = 0;
  freerange(end, (void*)PHYSTOP);

  for (int i = 0; i < MAX_PAGES; i++) {
    kern.page_ref_count[i] = 0;
  }
}


void
freerange(void *pa_start, void *pa_end)
{
  char *p;
  p = (char*)PGROUNDUP((uint64)pa_start);
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    kfree(p);
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void increment_page_ref_count(void *pa) {
  acquire(&kmem.lock);
  printf("acquired kmem.lock by hart %d\n", cpuid());
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
  kern.page_ref_count[index]++;
  release(&kmem.lock);
  printf("released kmem.lock by hart %d\n", cpuid());
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void decrement_page_ref_count(void *pa) {
  acquire(&kmem.lock);
  printf("acquired kmem.lock by hart %d\n", cpuid());
  int index = ((uint64)pa - KERNBASE) / PGSIZE;

  if (kern.page_ref_count[index] > 0) {
    kern.page_ref_count[index]--;
    if (kern.page_ref_count[index] == 0) {
      kfree(pa);
    }
  }
  release(&kmem.lock);
  printf("released kmem.lock by hart %d\n", cpuid());
}

int get_page_ref_count(void *pa) {
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
  return kern.page_ref_count[index];
}

/* Free the page of physical memory pointed at by pa, */
/* which normally should have been returned by a */
/* call to kalloc().  (The exception is when */
/* initializing the allocator; see kinit above.) */
void
kfree(void *pa) {
  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    panic("kfree");

  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  acquire(&kmem.lock);
  int index = ((uint64)pa - KERNBASE) / PGSIZE;

  /* Only free if reference count is zero */
  if (kern.page_ref_count[index] > 0) {
    kern.page_ref_count[index]--;
  }

  /* else will free the page */
  if (kern.page_ref_count[index] == 0) {
    memset(pa, 1, PGSIZE);
    struct run *r = (struct run*)pa;
    r->next = kmem.freelist;
    kmem.freelist = r;
    kern.numFreePages++;
  }

  release(&kmem.lock);
}

/* Allocate one 4096-byte page of physical memory. */
/* Returns a pointer that the kernel can use. */
/* Returns 0 if the memory cannot be allocated. */
void *
kalloc(void)
{
  struct run *r;

  acquire(&kmem.lock);
  printf("acquired kmem.lock by hart %d\n", cpuid());
  r = kmem.freelist;
  if(r)
    kmem.freelist = r->next;
  release(&kmem.lock);
  printf("released kmem.lock by hart %d\n", cpuid());

  if(r) {
    memset((char*)r, 5, PGSIZE); /* fill with junk */
    /* CMPT 332 GROUP 70 Change, Fall 2024 */
    increment_page_ref_count((void*)r);
    acquire(&kmem.lock);
    printf("acquired kmem.lock by hart %d\n", cpuid());
    kern.numFreePages--;
    release(&kmem.lock);
    printf("released kmem.lock by hart %d\n", cpuid());
  }
  return (void*)r;
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64
getNumFreePages(void)
{
  acquire(&kmem.lock);
  printf("acquired kmem.lock by hart %d\n", cpuid());
  uint64 free_pages = kern.numFreePages;
  release(&kmem.lock);
  printf("released kmem.lock by hart %d\n", cpuid());
  return free_pages;
}



