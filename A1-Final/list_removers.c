/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <list.h>


void *ListRemove(LIST* list) {
	NODE* nodeToRemove = NULL;
	void* itemToReturn = NULL;
    if (list == NULL) {
        printf("Error: \"ListRemove\", null list acquired.\n");
        return NULL;
    }

	if (list->current == NULL) {
		printf("Error: \"ListRemove\", no current item to remove.\n");
		return NULL;
	}

	nodeToRemove = list->current;
	itemToReturn = list->current->item;

	if (nodeToRemove->prev != NULL) {
		nodeToRemove->prev->next = nodeToRemove->next;
	} else {
		list->head = nodeToRemove->next;
	}

	if (nodeToRemove->next != NULL) {
		nodeToRemove->next->prev = nodeToRemove->prev;
	} else {
		list->tail = nodeToRemove->prev;
	}

	list->current = nodeToRemove->next;

    list->count--;

	return itemToReturn;
}


void ListFree(LIST *list, void (*itemFree)(void *)) {
	NODE *current = NULL;
	NODE *next;
	if (list == NULL) {
		printf("Error: \"ListFree\", null list acquired.\n");
		return;
	}

	current = list->head;

	/* Traverse and free each node */
	while (current != NULL) {
		next = current->next;

		/* Free the item using the provided function if it's not NULL */
		if (current->item && itemFree) {
			(*itemFree)(current->item);
		}

		/* Safely move to the next node */
		current = next;
	}

	/* Reset the list pointers */
	list->head = NULL;
	list->tail = NULL;
	list->current = NULL;
	list->count = 0;

}


void *ListTrim(LIST* list) {
	void* itemToReturn = NULL;
	NODE* nodeToRemove = NULL;
    if (list == NULL) {
        printf("Error: \"ListTrim\", null list acquired.\n");
        return NULL;
    }

	if (list->count == 0) {
		printf("Error: \"ListTrim\", the list is empty.\n");
		return NULL;
	}

	itemToReturn = list->tail->item;
	nodeToRemove = list->tail;


	if (list->count == 1) {
		list->head = NULL;
		list->tail = NULL;
		list->current = NULL;
	} else {
		list->tail = nodeToRemove->prev;
		list->tail->next = NULL;
		list->current = list->tail;
	}

	list->count--;

    return itemToReturn;
}



