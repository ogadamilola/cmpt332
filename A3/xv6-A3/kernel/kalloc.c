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
struct spinlock ref_lock;
int page_ref_count[MAX_PAGES];

void freerange(void *pa_start, void *pa_end);

extern char end[]; /* first address after kernel. */
                   /* defined by kernel.ld. */

struct run {
  struct run *next;
};

struct {
  struct spinlock lock;
  struct run *freelist;
  uint64 numFreePages;
} kmem;

void
kinit()
{
  initlock(&kmem.lock, "kmem");
  initlock(&ref_lock, "ref_lock");
  kmem.freelist = 0;
  kmem.numFreePages = 0;
  freerange(end, (void*)PHYSTOP);

  for (int i = 0; i < MAX_PAGES; i++) {
    page_ref_count[i] = 0;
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
  acquire(&ref_lock);
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
  page_ref_count[index]++;
  release(&ref_lock);
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void decrement_page_ref_count(void *pa) {
  acquire(&ref_lock);
  int index = ((uint64)pa - KERNBASE) / PGSIZE;

  if (page_ref_count[index] > 0) {
    page_ref_count[index]--;
    if (page_ref_count[index] == 0) {
      kfree(pa);
    }
  }
  release(&ref_lock);
}

int get_page_ref_count(void *pa) {
  int index = ((uint64)pa - KERNBASE) / PGSIZE;
  return page_ref_count[index];
}

/* Free the page of physical memory pointed at by pa, */
/* which normally should have been returned by a */
/* call to kalloc().  (The exception is when */
/* initializing the allocator; see kinit above.) */
void
kfree(void *pa)
{
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    panic("kfree");

  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  decrement_page_ref_count(pa);
  if (get_page_ref_count(pa) > 0) {
    /* do not free the page if ref count is still > 0 */
    return;
  }

  /* Fill with junk to catch dangling refs. */
  memset(pa, 1, PGSIZE);

  r = (struct run*)pa;

  acquire(&kmem.lock);
  r->next = kmem.freelist;
  kmem.freelist = r;
  kmem.numFreePages++;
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
  r = kmem.freelist;
  if(r)
    kmem.freelist = r->next;
  release(&kmem.lock);

  if(r) {
    memset((char*)r, 5, PGSIZE); /* fill with junk */
    /* CMPT 332 GROUP 70 Change, Fall 2024 */
    increment_page_ref_count((void*)r);
    acquire(&kmem.lock);
    kmem.numFreePages--;
    release(&kmem.lock);
  }
  return (void*)r;
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
uint64
getNumFreePages(void)
{
  acquire(&kmem.lock);
  uint64 free_pages = kmem.numFreePages;
  release(&kmem.lock);
  return free_pages;
}



