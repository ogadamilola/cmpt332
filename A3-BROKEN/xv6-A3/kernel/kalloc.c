/* Physical memory allocator, for user processes, */
/* kernel stacks, page-table pages, */
/* and pipe buffers. Allocates whole 4096-byte pages. */

#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "riscv.h"
#include "defs.h"



void freerange(void *pa_start, void *pa_end);
void init_refcounts(void);

extern char end[]; /* first address after kernel. */
                   /* defined by kernel.ld. */


/* CMPT 332 GROUP 70 Change, Fall 2024 */
#define MAX_PAGES 5000
/* CMPT 332 GROUP 70 Change, Fall 2024 */
struct {
  struct spinlock lock;
  int refcounts[MAX_PAGES];
} pageref;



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
  freerange(end, (void*)PHYSTOP);
  /* CMPT 332 GROUP 70 Change, Fall 2024 */
  init_refcounts();
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void init_refcounts(void) {
  initlock(&pageref.lock, "pageref");
  for (int i = 0; i < MAX_PAGES; i++) {
    pageref.refcounts[i] = 0;
  }
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
int padr_to_index(uint64 padr) {
  return (padr / PGSIZE) % MAX_PAGES;
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void inc_refcount(uint64 pa) {
  int index = padr_to_index(pa);
  acquire(&pageref.lock);
  pageref.refcounts[index]++;
  release(&pageref.lock);
}

/* CMPT 332 GROUP 70 Change, Fall 2024 */
void dec_refcount(uint64 pa) {
  int index = padr_to_index(pa);
  acquire(&pageref.lock);
  if (--pageref.refcounts[index] == 0) {
    kfree((void*)pa);
  }
  release(&pageref.lock);
}


void
freerange(void *pa_start, void *pa_end)
{
  char *p;
  p = (char*)PGROUNDUP((uint64)pa_start);
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    kfree(p);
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

  /* Fill with junk to catch dangling refs. */
  memset(pa, 1, PGSIZE);

  r = (struct run*)pa;

  acquire(&kmem.lock);
  r->next = kmem.freelist;
  kmem.freelist = r;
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

  if(r)
    memset((char*)r, 5, PGSIZE); /* fill with junk */
  return (void*)r;
}
