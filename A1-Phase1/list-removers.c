/* Dami Adetula ola746 11279065 */
/* Zach Sousa zss473 11302839 */

#include <stdio.h>
#include <stdlib.h>
#include <list.h>


void *ListRemove(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListRemove\", null list acquired. \n"); 
	}		

	else{
	    printf("Got to procedure \"Entering ListRemove argument(s)\" \n"); 
	}

}

void ListFree(LIST* list,void(*itemFree) (void*itemFree)){
	if (list == NULL){
	    printf("Error in procedure \"ListFree\", null list acquired. \n" ); 
	}
	
	if (itemFree == NULL){
	    printf("Error in procedure \"ListFree\", null item acquired. \n" ); 
	} 	

	else{
	    printf("Got to procedure \"Entering ListFree argument(s)\" \n"); 
	}

}

void *ListTrim(LIST* list){
	if (list == NULL){
	    printf("Error in procedure \"ListTrim\", null list acquired. \n" ); 
	}
	
	else{
	    printf("Got to procedure \"Entering ListTrim argument(s)\" \n "); 
	}

}


