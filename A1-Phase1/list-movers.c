/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <list.h>

void *ListFirst(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListFirst\", null list acquired. \n"); 
	}		

	else{
	    printf("Got to procedure \"Entering ListFirst argument(s)\" \n"); 
	}

}


void *ListLast(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListLast\", null list acquired. \n"); 
	}		

	else{
	    printf("Got to procedure \"Entering ListLast argument(s)\" \n"); 
	}

}

void *ListNext(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListNext\", null list acquired. \n" ); 
	}		

	else{
	    printf("Got to procedure \"Entering ListNext argument(s)\" \n"); 
	}

}

void *ListPrev(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListPrev\", null list acquired. \n" ); 
	}		

	else{
	    printf("Got to procedure \"Entering ListPrev argument(s)\" \n"); 
	}

}


void *ListCurr(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListCurr\", null list acquired. \n" ); 
	}		

	else{
	    printf("Got to procedure \"Entering ListCurr argument(s)\" \n"); 
	}

}


void *ListSearch(LIST* list, int (*comparator) (void* item1, void* item2), 
	void* comparisonArg){
	if (list == NULL){
	    printf("Error in procedure \"ListSearch\", 
			    null list acquired. \n"); 
	}

	else{
	    printf("Got to procedure \"Entering ListSearch argument(s)\" \n"); 
	}
}
